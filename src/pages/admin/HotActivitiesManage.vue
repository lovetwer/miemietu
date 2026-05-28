<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { showToast, showSuccessToast, showDialog } from 'vant'
import { adminGetHotActivities, adminCreateHotActivity, adminUpdateHotActivity, adminDeleteHotActivity, type HotActivity } from '@/api/hotActivities'
import { useAuthStore } from '@/stores/auth'

const authStore = useAuthStore()
const list = ref<HotActivity[]>([])
const loading = ref(false)
const saving = ref(false)
const showForm = ref(false)
const isEditing = ref(false)
const editId = ref(0)
const title = ref('')
const description = ref('')
const linkUrl = ref('')
const color = ref('#ff6b35')
const imageUrl = ref('')
const imageFile = ref<File | null>(null)
const imageInput = ref<HTMLInputElement | null>(null)
const uploading = ref(false)
const sortOrder = ref('0')

async function loadList() {
  loading.value = true
  try { const res = await adminGetHotActivities(); if (res.code === 0) list.value = res.data || [] }
  finally { loading.value = false }
}

function openCreate() {
  isEditing.value = false; editId.value = 0
  title.value = ''; description.value = ''; linkUrl.value = ''
  color.value = '#ff6b35'; imageUrl.value = ''; imageFile.value = null; sortOrder.value = '0'
  if (imageInput.value) imageInput.value.value = ''
  showForm.value = true
}

function openEdit(item: HotActivity) {
  isEditing.value = true; editId.value = item.id
  title.value = item.title; description.value = item.description || ''
  linkUrl.value = item.link_url; color.value = item.color || '#ff6b35'
  imageUrl.value = item.image_url || ''; imageFile.value = null
  sortOrder.value = String(item.sort_order || 0)
  showForm.value = true
}

function onImageChange(e: Event) {
  const input = e.target as HTMLInputElement
  if (input.files && input.files[0]) {
    imageFile.value = input.files[0]
    imageUrl.value = ''
  }
}

async function uploadImage() {
  if (!imageFile.value) return null
  uploading.value = true
  try {
    const formData = new FormData()
    formData.append('file', imageFile.value)
    formData.append('type', 'hotimg')
    const res = await fetch('/api/v1/upload', {
      method: 'POST',
      headers: { 'Authorization': `Bearer ${authStore.token}` },
      body: formData,
    })
    const data = await res.json() as { code: number; data?: { url?: string }; message?: string }
    if (data.code === 0 && data.data) {
      return data.data.url || ''
    } else {
      showToast(data.message || '上传失败')
      return null
    }
  } catch {
    showToast('上传失败')
    return null
  } finally {
    uploading.value = false
  }
}

async function handleSubmit() {
  if (!title.value.trim()) { showToast('请输入活动标题'); return }
  if (!linkUrl.value.trim()) { showToast('请输入链接'); return }
  saving.value = true
  try {
    let finalImageUrl = imageUrl.value
    if (imageFile.value) {
      const uploaded = await uploadImage()
      if (!uploaded) { saving.value = false; return }
      finalImageUrl = uploaded
    }
    const payload = {
      title: title.value.trim(),
      description: description.value.trim(),
      link_url: linkUrl.value.trim(),
      color: color.value,
      image_url: finalImageUrl,
      sort_order: parseInt(sortOrder.value) || 0,
    }
    let res
    if (isEditing.value) {
      res = await adminUpdateHotActivity(editId.value, payload)
    } else {
      res = await adminCreateHotActivity(payload)
    }
    if (res.code === 0) {
      showSuccessToast(isEditing.value ? '更新成功' : '创建成功')
      showForm.value = false
      imageFile.value = null
      if (imageInput.value) imageInput.value.value = ''
      loadList()
    } else {
      showToast(res.message || '操作失败')
    }
  } catch { showToast('操作失败') }
  finally { saving.value = false }
}

async function handleDelete(id: number) {
  const ok = await showDialog({ title: '确认', message: '确定删除这条活动吗？' }).catch(() => false)
  if (!ok) return
  const res = await adminDeleteHotActivity(id)
  if (res.code === 0) { showSuccessToast('已删除'); loadList() }
}

function formatDate(d: string) { if (!d) return ''; return d.replace('T', ' ').slice(0, 19) }

onMounted(loadList)
</script>

<template>
  <div class="page">
    <div class="page-bar">
      <h1 class="page-title">热门活动</h1>
      <button class="btn btn-dark" @click="openCreate()">新建活动</button>
    </div>

    <div v-if="loading" class="loading"><div class="spinner"></div></div>
    <div v-else-if="list.length === 0" class="empty">暂无热门活动</div>

    <div v-else class="list">
      <div v-for="item in list" :key="item.id" class="card">
        <div v-if="item.image_url" class="card-thumb">
          <img :src="item.image_url" alt="" />
        </div>
        <div class="card-bd">
          <h3 class="atitle">{{ item.title }}</h3>
          <p v-if="item.description" class="adesc">{{ item.description }}</p>
          <a class="alink" :href="item.link_url" target="_blank">{{ item.link_url }}</a>
          <div class="ameta">
            <span class="acolor" :style="{ background: item.color }"></span>
            <span class="ctime">{{ formatDate(item.created_at) }}</span>
            <span v-if="item.sort_order" class="csort">排序: {{ item.sort_order }}</span>
          </div>
        </div>
        <div class="card-act">
          <button class="btn btn-info" @click="openEdit(item)">编辑</button>
          <button class="btn btn-del-sm" @click="handleDelete(item.id)">删除</button>
        </div>
      </div>
    </div>

    <div v-if="showForm" class="overlay" @click.self="showForm = false">
      <div class="modal-wide">
        <div class="modal-hd">
          <h2>{{ isEditing ? '编辑活动' : '新建热门活动' }}</h2>
          <button class="close-btn" @click="showForm = false">&times;</button>
        </div>
        <div class="form-group">
          <label>活动标题</label>
          <input v-model="title" type="text" placeholder="例如：京东618大促" />
        </div>
        <div class="form-group">
          <label>活动描述（选填）</label>
          <input v-model="description" type="text" placeholder="简短描述" />
        </div>
        <div class="form-group">
          <label>活动链接</label>
          <input v-model="linkUrl" type="text" placeholder="https://..." />
        </div>
        <div class="form-row">
          <div class="form-group">
            <label>背景色</label>
            <div class="color-row">
              <input v-model="color" type="color" class="color-picker" />
              <input v-model="color" type="text" class="color-text" placeholder="#ff6b35" />
            </div>
          </div>
          <div class="form-group">
            <label>排序（小的在前）</label>
            <input v-model="sortOrder" type="number" placeholder="0" min="0" />
          </div>
        </div>
        <div class="form-group">
          <label>封面图（选填）</label>
          <div v-if="imageUrl && !imageFile" class="img-preview">
            <img :src="imageUrl" alt="" />
            <button class="img-rm" @click="imageUrl = ''">&times;</button>
          </div>
          <div v-else-if="imageFile" class="img-selected">
            <span>{{ imageFile.name }}</span>
            <span v-if="uploading" class="uploading-tag">上传中...</span>
            <button class="img-rm-small" @click="imageFile = null; if (imageInput) imageInput.value = ''">&times;</button>
          </div>
          <label v-else class="img-upload-btn">
            <input ref="imageInput" type="file" accept="image/*" @change="onImageChange" style="display:none" />
            <span>+ 选择图片</span>
          </label>
        </div>
        <div class="modal-act">
          <button class="btn btn-ghost" @click="showForm = false">取消</button>
          <button class="btn btn-dark" :disabled="saving || uploading" @click="handleSubmit">
            {{ saving ? '保存中...' : (isEditing ? '更新' : '创建') }}
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.page { min-width: 0; }
.page-bar { display: flex; align-items: center; justify-content: space-between; margin-bottom: 20px; }
.page-title { font-size: 22px; font-weight: 700; color: #1a1a1a; margin: 0; letter-spacing: -.3px; }

.list { display: flex; flex-direction: column; gap: 12px; }
.card { background: #fff; border-radius: 14px; padding: 18px 20px; display: flex; align-items: center; gap: 16px; box-shadow: 0 1px 3px rgba(0,0,0,.04); }
.card-bd { flex: 1; min-width: 0; }
.atitle { font-size: 15px; font-weight: 600; color: #222; margin: 0 0 6px; }
.alink { font-size: 13px; color: #4f6ef7; word-break: break-all; display: block; margin-bottom: 10px; }
.ameta { display: flex; gap: 14px; font-size: 12px; color: #aaa; }
.ctime { color: #bbb; }
.card-act { flex-shrink: 0; display: flex; gap: 6px; }
.card-thumb { width: 80px; height: 60px; border-radius: 8px; overflow: hidden; flex-shrink: 0; background: #f5f5f5; }
.card-thumb img { width: 100%; height: 100%; object-fit: cover; }
.adesc { font-size: 12px; color: #888; margin: 0 0 6px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.acolor { display: inline-block; width: 12px; height: 12px; border-radius: 3px; }
.csort { color: #bbb; }

.btn { padding: 5px 14px; border: none; border-radius: 7px; font-size: 12px; font-weight: 500; cursor: pointer; transition: all .15s; }
.btn-dark { padding: 9px 24px; background: #1a1a1a; color: #fff; border: none; border-radius: 10px; font-size: 13px; font-weight: 600; cursor: pointer; }
.btn-dark:hover { background: #333; }
.btn-dark:disabled { opacity: .5; cursor: not-allowed; }
.btn-del-sm { padding: 5px 14px; background: transparent; color: #ef4444; border: 1px solid #fce4ec; border-radius: 7px; font-size: 12px; cursor: pointer; }
.btn-del-sm:hover { background: #fef2f2; }
.btn-ghost { padding: 9px 24px; background: #f5f5f5; color: #666; border: none; border-radius: 10px; font-size: 13px; font-weight: 600; cursor: pointer; }

.overlay { position: fixed; inset: 0; background: rgba(0,0,0,.35); display: flex; align-items: center; justify-content: center; z-index: 1000; }
.modal-wide { background: #fff; border-radius: 16px; padding: 24px; width: 90%; max-width: 520px; max-height: 90vh; overflow-y: auto; }
.modal-hd { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
.modal-hd h2 { font-size: 18px; font-weight: 700; color: #1a1a1a; margin: 0; }
.close-btn { width: 32px; height: 32px; border: none; background: #f5f5f5; border-radius: 50%; font-size: 20px; cursor: pointer; display: flex; align-items: center; justify-content: center; color: #666; }
.close-btn:hover { background: #e5e5e5; }
.form-group { margin-bottom: 16px; }
.form-group label { display: block; font-size: 13px; font-weight: 600; color: #333; margin-bottom: 6px; }
.form-group input { width: 100%; padding: 10px 14px; border: 1px solid #e5e5e5; border-radius: 10px; font-size: 14px; outline: none; box-sizing: border-box; }
.form-group input:focus { border-color: #aaa; }
.modal-act { display: flex; gap: 10px; justify-content: flex-end; margin-top: 20px; }

.form-row { display: flex; gap: 14px; }
.color-row { display: flex; gap: 8px; align-items: center; }
.color-picker { width: 44px; height: 38px; padding: 2px; border: 1px solid #e5e5e5; border-radius: 8px; cursor: pointer; }
.color-text { flex: 1; }

.img-preview { position: relative; border-radius: 10px; overflow: hidden; }
.img-preview img { width: 100%; max-height: 160px; object-fit: cover; display: block; border-radius: 10px; }
.img-rm { position: absolute; top: 8px; right: 8px; width: 26px; height: 26px; border-radius: 50%; background: rgba(0,0,0,.6); color: #fff; border: none; font-size: 16px; cursor: pointer; display: flex; align-items: center; justify-content: center; }
.img-selected { padding: 10px 14px; background: #f5f5f5; border-radius: 10px; font-size: 13px; color: #666; display: flex; align-items: center; gap: 8px; }
.img-rm-small { margin-left: auto; width: 22px; height: 22px; border-radius: 50%; background: transparent; color: #999; border: none; font-size: 16px; cursor: pointer; display: flex; align-items: center; justify-content: center; line-height: 1; }
.img-rm-small:hover { background: #e5e5e5; color: #555; }
.uploading-tag { color: #4f6ef7; font-size: 12px; }
.img-upload-btn { display: flex; align-items: center; justify-content: center; height: 80px; border: 1px dashed #ddd; border-radius: 10px; cursor: pointer; color: #999; font-size: 13px; background: #fafafa; transition: border-color .2s; }
.img-upload-btn:hover { border-color: #aaa; }

.btn-info { background: #f0f4ff; color: #4f6ef7; }
.btn-info:hover { background: #e0e7ff; }
.empty { padding: 48px; text-align: center; color: #bbb; font-size: 14px; }
.loading { display: flex; justify-content: center; padding: 60px 0; }
.spinner { width: 30px; height: 30px; border: 3px solid #eee; border-top-color: #bbb; border-radius: 50%; animation: spin .6s linear infinite; }
@keyframes spin { to { transform: rotate(360deg); } }
</style>