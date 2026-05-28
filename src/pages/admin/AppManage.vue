<script setup lang="ts">
import { ref, onMounted, computed } from 'vue'
import { uploadApk, presignApk, confirmApkUpload, getAppVersions, deleteAppVersion } from '@/api/app'
import type { AppVersion } from '@/types'

const versions = ref<AppVersion[]>([])
const loading = ref(false)
const uploading = ref(false)
const uploadMsg = ref('')
const uploadOk = ref(false)
const uploadProgress = ref(0)

const form = ref({
  version_name: '',
  version_code: 1,
  changelog: '',
  force_update: 0,
})

const fileInput = ref<HTMLInputElement | null>(null)
const selectedFile = ref<File | null>(null)

function suggestNextVersionName(current: string): string {
  if (!current) return '1.0.1'
  const parts = current.split('.')
  if (parts.length === 3) {
    parts[2] = String(parseInt(parts[2]) + 1)
  } else if (parts.length === 2) {
    parts.push('1')
  } else {
    return current + '.1'
  }
  return parts.join('.')
}

function autoFillForm() {
  const active = versions.value.filter(v => v.status === 1)
  if (active.length === 0) {
    form.value.version_name = '1.0.0'
    form.value.version_code = 1
    return
  }
  const latest = active.reduce((max, v) => v.version_code > max.version_code ? v : max, active[0])
  form.value.version_name = suggestNextVersionName(latest.version_name)
  form.value.version_code = latest.version_code + 1
}

function handleFileChange(e: Event) {
  const input = e.target as HTMLInputElement
  const file = input.files?.[0]
  if (!file) return
  if (!file.name.toLowerCase().endsWith('.apk')) {
    uploadMsg.value = '仅支持 APK 文件'
    return
  }
  selectedFile.value = file
  uploadMsg.value = ''
}

function formatSize(bytes: number): string {
  if (bytes < 1024) return bytes + ' B'
  if (bytes < 1024 * 1024) return (bytes / 1024).toFixed(1) + ' KB'
  return (bytes / (1024 * 1024)).toFixed(1) + ' MB'
}

function formatDate(dateStr: string) {
  if (!dateStr) return ''
  return dateStr.replace('T', ' ').substring(0, 19)
}

async function loadVersions() {
  loading.value = true
  try {
    const res = await getAppVersions()
    if (res.code === 0 && res.data) {
      versions.value = res.data
      if (!form.value.version_name) autoFillForm()
    }
  } finally {
    loading.value = false
  }
}

async function directUpload(): Promise<void> {
  const fd = new FormData()
  fd.append('file', selectedFile.value!)
  fd.append('version_name', form.value.version_name)
  fd.append('version_code', String(form.value.version_code))
  fd.append('changelog', form.value.changelog)
  fd.append('force_update', String(form.value.force_update))

  const res = await uploadApk(fd)
  if (res.code !== 0) {
    throw new Error(res.message || '直传失败')
  }
}

async function presignedUpload(): Promise<void> {
  const presignRes = await presignApk(form.value.version_code)
  if (presignRes.code !== 0 || !presignRes.data) {
    throw new Error(presignRes.message || '获取上传地址失败')
  }

  const { presigned_url, key, apk_url } = presignRes.data

  await new Promise<void>((resolve, reject) => {
    const xhr = new XMLHttpRequest()
    xhr.timeout = 600000

    xhr.upload.onprogress = (e) => {
      if (e.lengthComputable) {
        uploadProgress.value = Math.round((e.loaded / e.total) * 100)
      }
    }

    xhr.onload = () => {
      if (xhr.status >= 200 && xhr.status < 300) {
        resolve()
      } else {
        reject(new Error(`直传R2失败 (HTTP ${xhr.status})`))
      }
    }

    xhr.onerror = () => reject(new Error('CORS_ERROR'))
    xhr.ontimeout = () => reject(new Error('上传超时'))

    xhr.open('PUT', presigned_url)
    xhr.setRequestHeader('Content-Type', 'application/vnd.android.package-archive')
    xhr.send(selectedFile.value)
  })

  const confirmRes = await confirmApkUpload({
    version_name: form.value.version_name,
    version_code: form.value.version_code,
    apk_url,
    apk_key: key,
    apk_size: selectedFile.value!.size,
    changelog: form.value.changelog,
    force_update: form.value.force_update,
  })

  if (confirmRes.code !== 0) {
    throw new Error(confirmRes.message || '保存版本信息失败')
  }
}

async function handleUpload() {
  if (!selectedFile.value) {
    uploadMsg.value = '请选择 APK 文件'
    return
  }
  if (!form.value.version_name || !form.value.version_code) {
    uploadMsg.value = '请填写版本名称和版本号'
    return
  }

  uploading.value = true
  uploadMsg.value = ''
  uploadOk.value = false
  uploadProgress.value = 0

  try {
    try {
      uploadMsg.value = '正在获取上传通道...'
      await presignedUpload()
    } catch (presignErr: any) {
      const msg = presignErr?.message || String(presignErr)

      if (msg === 'CORS_ERROR') {
        uploadMsg.value = '直传通道受限，切换为代理上传...'
        uploadProgress.value = 0
        await directUpload()
      } else if (msg.includes('获取上传地址失败')) {
        uploadMsg.value = '直传通道不可用，切换为代理上传...'
        await directUpload()
      } else {
        uploadMsg.value = '直传通道异常，尝试代理上传...'
        await directUpload()
      }
    }

    uploadMsg.value = '上传成功'
    uploadOk.value = true
    selectedFile.value = null
    if (fileInput.value) fileInput.value.value = ''
    form.value.version_name = suggestNextVersionName(form.value.version_name)
    form.value.version_code++
    form.value.changelog = ''
    form.value.force_update = 0
    await loadVersions()
  } catch (e: any) {
    uploadMsg.value = e.message || '上传失败'
  } finally {
    uploading.value = false
    uploadProgress.value = 0
  }
}

async function handleDelete(item: AppVersion) {
  if (!confirm(`确定删除版本 ${item.version_name} (${item.version_code}) 吗？`)) return
  const res = await deleteAppVersion(item.id)
  if (res.code === 0) {
    versions.value = versions.value.filter(v => v.id !== item.id)
  }
}

const latestVersion = computed(() => {
  const active = versions.value.filter(v => v.status === 1)
  if (active.length === 0) return null
  return active.reduce((max, v) => v.version_code > max.version_code ? v : max, active[0])
})

const latestCode = computed(() => latestVersion.value?.version_code || 0)

onMounted(loadVersions)
</script>

<template>
  <div class="app-manage">
    <div class="page-title-bar">
      <h2>软件更新</h2>
      <span v-if="latestVersion" class="version-hint">
        当前版本: {{ latestVersion.version_name }} (build {{ latestVersion.version_code }})
      </span>
      <span v-else class="version-hint">暂无上线版本</span>
    </div>

    <div class="card upload-card">
      <h3 class="card-title">上传新版本</h3>
      <div class="form-grid">
        <div class="form-group">
          <label>版本名称</label>
          <input
            v-model="form.version_name"
            type="text"
            placeholder="例如: 1.0.0"
            class="form-input"
          />
        </div>
        <div class="form-group">
          <label>版本号 <span class="label-tip">（数字，递增）</span></label>
          <input
            v-model.number="form.version_code"
            type="number"
            placeholder="例如: 1"
            min="1"
            class="form-input"
          />
        </div>
        <div class="form-group">
          <label>更新日志</label>
          <textarea
            v-model="form.changelog"
            placeholder="描述此版本的更新内容..."
            rows="3"
            class="form-input form-textarea"
          ></textarea>
        </div>
        <div class="form-group">
          <label>
            <input type="checkbox" v-model="form.force_update" :true-value="1" :false-value="0" />
            强制更新（用户必须更新才能继续使用）
          </label>
        </div>
        <div class="form-group">
          <label>选择 APK 文件</label>
          <div class="file-picker">
            <input
              ref="fileInput"
              type="file"
              accept=".apk"
              class="file-input-hidden"
              @change="handleFileChange"
            />
            <button class="btn-select" @click="fileInput?.click()">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11"/><line x1="16" y1="5" x2="22" y2="5"/><line x1="19" y1="2" x2="19" y2="8"/></svg>
              选择文件
            </button>
            <span v-if="selectedFile" class="file-name">
              {{ selectedFile.name }} ({{ formatSize(selectedFile.size) }})
            </span>
            <span v-else class="file-none">未选择文件（仅支持 .apk，最大 200MB）</span>
          </div>
        </div>
      </div>
      <button
        class="btn-upload"
        :disabled="uploading || !selectedFile"
        @click="handleUpload"
      >
        <svg v-if="uploading" class="spin" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M21 12a9 9 0 1 1-6.219-8.56"/></svg>
        <svg v-else width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="17 8 12 3 7 8"/><line x1="12" y1="3" x2="12" y2="15"/></svg>
        <span>{{ uploading ? (uploadProgress > 0 ? `上传中 ${uploadProgress}%` : '上传中...') : '上传新版本' }}</span>
      </button>
      <div v-if="uploading && uploadProgress > 0" class="progress-bar">
        <div class="progress-fill" :style="{ width: uploadProgress + '%' }"></div>
      </div>
      <p v-if="uploadMsg" class="msg" :class="{ ok: uploadOk }">{{ uploadMsg }}</p>
    </div>

    <div class="card list-card">
      <h3 class="card-title">版本列表</h3>
      <div v-if="loading" class="loading-box">加载中...</div>
      <table v-else-if="versions.length" class="data-table">
        <thead>
          <tr>
            <th style="width: 120px">版本名称</th>
            <th style="width: 80px">版本号</th>
            <th style="width: 100px">文件大小</th>
            <th>更新日志</th>
            <th style="width: 80px">强制更新</th>
            <th style="width: 140px">上传时间</th>
            <th style="width: 80px">操作</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="item in versions" :key="item.id">
            <td>
              <span class="vn">{{ item.version_name }}</span>
              <span v-if="item.version_code === latestCode" class="tag-latest">最新</span>
            </td>
            <td>{{ item.version_code }}</td>
            <td>{{ formatSize(item.apk_size) }}</td>
            <td>
              <span class="changelog-text">{{ item.changelog || '无' }}</span>
            </td>
            <td>
              <span v-if="item.force_update" class="badge-danger">是</span>
              <span v-else class="badge-muted">否</span>
            </td>
            <td>{{ formatDate(item.created_at) }}</td>
            <td>
              <button class="btn-del" @click="handleDelete(item)">删除</button>
            </td>
          </tr>
        </tbody>
      </table>
      <div v-else class="empty-box">暂无版本记录</div>
    </div>
  </div>
</template>

<style scoped>
.app-manage {
  max-width: 960px;
}

.page-title-bar {
  display: flex;
  align-items: baseline;
  gap: 16px;
  margin-bottom: 20px;
}

.page-title-bar h2 {
  font-size: 22px;
  font-weight: 700;
  color: #111;
  margin: 0;
}

.version-hint {
  font-size: 13px;
  color: #999;
}

.card {
  background: #fff;
  border-radius: 14px;
  padding: 20px;
  margin-bottom: 16px;
  box-shadow: 0 1px 4px rgba(0, 0, 0, 0.05);
}

.card-title {
  font-size: 16px;
  font-weight: 600;
  color: #222;
  margin: 0 0 20px;
}

.form-grid {
  display: flex;
  flex-direction: column;
  gap: 16px;
  margin-bottom: 20px;
}

.form-group {
  display: flex;
  flex-direction: column;
  gap: 6px;
}

.form-group label {
  font-size: 13px;
  font-weight: 500;
  color: #555;
}

.label-tip {
  font-weight: 400;
  color: #aaa;
  font-size: 12px;
}

.form-input {
  padding: 9px 14px;
  border: 1.5px solid #e5e5e5;
  border-radius: 10px;
  font-size: 14px;
  color: #333;
  outline: none;
  background: #fafafa;
  transition: border 0.2s;
  box-sizing: border-box;
}

.form-input:focus {
  border-color: #aaa;
  background: #fff;
}

.form-textarea {
  resize: vertical;
  font-family: inherit;
}

.file-picker {
  display: flex;
  align-items: center;
  gap: 12px;
}

.file-input-hidden {
  display: none;
}

.btn-select {
  display: flex;
  align-items: center;
  gap: 6px;
  padding: 9px 16px;
  border: 1.5px dashed #d0d0d0;
  border-radius: 10px;
  background: #fafafa;
  color: #555;
  font-size: 13px;
  cursor: pointer;
  transition: all 0.2s;
  flex-shrink: 0;
}

.btn-select:hover {
  border-color: #aaa;
  color: #333;
}

.file-name {
  font-size: 13px;
  color: #333;
  font-weight: 500;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.file-none {
  font-size: 13px;
  color: #bbb;
}

.btn-upload {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  padding: 11px 24px;
  border: none;
  border-radius: 10px;
  background: #333;
  color: #fff;
  font-size: 14px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.2s;
}

.btn-upload:hover {
  background: #555;
}

.btn-upload:disabled {
  background: #d0d0d0;
  cursor: not-allowed;
}

.progress-bar {
  margin-top: 12px;
  height: 6px;
  background: #f0f0f0;
  border-radius: 3px;
  overflow: hidden;
}

.progress-fill {
  height: 100%;
  background: #333;
  border-radius: 3px;
  transition: width 0.3s ease;
}

.msg {
  margin-top: 12px;
  font-size: 13px;
  color: #e53935;
}

.msg.ok {
  color: #2e7d32;
}

.spin {
  animation: spin 0.7s linear infinite;
}

@keyframes spin {
  to { transform: rotate(360deg); }
}

.data-table {
  width: 100%;
  border-collapse: collapse;
  font-size: 14px;
}

.data-table th {
  text-align: left;
  padding: 10px 12px;
  font-size: 12px;
  font-weight: 600;
  color: #999;
  text-transform: uppercase;
  border-bottom: 2px solid #f0f0f0;
}

.data-table td {
  padding: 12px;
  border-bottom: 1px solid #f5f5f5;
  color: #444;
  vertical-align: middle;
}

.vn {
  font-weight: 600;
  color: #222;
}

.tag-latest {
  display: inline-block;
  margin-left: 6px;
  font-size: 10px;
  font-weight: 600;
  padding: 2px 7px;
  border-radius: 6px;
  background: #e8f5e9;
  color: #2e7d32;
}

.changelog-text {
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
  color: #666;
  font-size: 13px;
  line-height: 1.4;
}

.badge-danger {
  font-size: 12px;
  font-weight: 600;
  padding: 3px 10px;
  border-radius: 8px;
  background: #fce4ec;
  color: #c62828;
}

.badge-muted {
  font-size: 12px;
  font-weight: 600;
  padding: 3px 10px;
  border-radius: 8px;
  background: #f5f5f5;
  color: #999;
}

.btn-del {
  padding: 5px 14px;
  border: 1px solid #fce4ec;
  border-radius: 8px;
  background: transparent;
  color: #c62828;
  font-size: 12px;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.15s;
}

.btn-del:hover {
  background: #fce4ec;
}

.loading-box,
.empty-box {
  text-align: center;
  padding: 40px;
  color: #bbb;
  font-size: 14px;
}
</style>