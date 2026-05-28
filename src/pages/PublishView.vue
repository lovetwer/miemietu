<script setup lang="ts">
import { ref, onBeforeUnmount } from 'vue'
import { useRouter } from 'vue-router'
import { createYangmao } from '@/api/yangmao'
import { uploadImage } from '@/api/upload'

const router = useRouter()
const loading = ref(false)
const uploadingCover = ref(false)
const uploadingContent = ref(false)
const title = ref('')
const earnings = ref('')
const category = ref('')
const difficulty = ref('easy')
const content = ref('')
const coverImage = ref('')
const coverPreview = ref('')
const sourceUrl = ref('')
const errorMsg = ref('')
const success = ref(false)
const coverFileInput = ref<HTMLInputElement | null>(null)
const contentFileInput = ref<HTMLInputElement | null>(null)
const contentTextarea = ref<HTMLTextAreaElement | null>(null)
const contentStatus = ref('')

const categoryOptions = ['金融薅毛', '电商优惠', '话费流量', '会员权益', '其他']
const difficultyOptions = [
  { value: 'easy', label: '简单' },
  { value: 'medium', label: '中等' },
  { value: 'hard', label: '困难' },
]

onBeforeUnmount(() => {
  if (coverPreview.value) URL.revokeObjectURL(coverPreview.value)
})

function triggerCoverInput() {
  coverFileInput.value?.click()
}

function triggerContentImageInput() {
  const el = contentFileInput.value || document.getElementById('content-file-input') as HTMLInputElement | null
  if (!el) {
    contentStatus.value = '错误：找不到文件选择器'
    return
  }
  contentFileInput.value = el
  el.value = ''
  el.click()
}

async function handleCoverChange(e: Event) {
  const input = e.target as HTMLInputElement
  const file = input.files?.[0]
  if (!file) return

  if (file.size > 2 * 1024 * 1024) {
    errorMsg.value = '图片大小不能超过 2MB'
    return
  }

  if (coverPreview.value) URL.revokeObjectURL(coverPreview.value)
  coverPreview.value = URL.createObjectURL(file)
  uploadingCover.value = true
  errorMsg.value = ''

  try {
    const res = await uploadImage(file, 'titleimg')
    if (res.code === 0 && res.data) {
      coverImage.value = res.data.url
    } else {
      errorMsg.value = res.message || '上传失败'
      if (coverPreview.value) URL.revokeObjectURL(coverPreview.value)
      coverPreview.value = ''
    }
  } catch {
    errorMsg.value = '上传失败，请重试'
    if (coverPreview.value) URL.revokeObjectURL(coverPreview.value)
    coverPreview.value = ''
  } finally {
    uploadingCover.value = false
    if (input) input.value = ''
  }
}

function removeCover() {
  if (coverPreview.value) URL.revokeObjectURL(coverPreview.value)
  coverPreview.value = ''
  coverImage.value = ''
}

async function handleContentImageChange(e: Event) {
  const input = e.target as HTMLInputElement
  const file = input.files?.[0]
  if (!file) return

  if (file.size > 2 * 1024 * 1024) {
    contentStatus.value = '图片大小不能超过 2MB'
    setTimeout(() => { contentStatus.value = '' }, 3000)
    return
  }

  uploadingContent.value = true
  contentStatus.value = '上传中...'

  try {
    const res = await uploadImage(file, 'contentimg')
    if (res.code === 0 && res.data) {
      insertTextAtCursor(`![图片](${res.data.url})\n`)
      contentStatus.value = '图片已插入'
      setTimeout(() => { contentStatus.value = '' }, 2000)
    } else {
      contentStatus.value = res.message || '图片上传失败'
      setTimeout(() => { contentStatus.value = '' }, 5000)
    }
  } catch {
    contentStatus.value = '图片上传失败，请重试'
    setTimeout(() => { contentStatus.value = '' }, 5000)
  } finally {
    uploadingContent.value = false
    if (input) input.value = ''
  }
}

function insertTextAtCursor(text: string) {
  const textarea = contentTextarea.value
  if (!textarea) {
    content.value += text
    return
  }
  textarea.focus()
  const start = textarea.selectionStart
  const end = textarea.selectionEnd
  textarea.setRangeText(text, start, end, 'end')
  content.value = textarea.value
}

async function handleSubmit() {
  errorMsg.value = ''
  if (!title.value.trim()) { errorMsg.value = '请输入标题'; return }
  if (!earnings.value.trim()) { errorMsg.value = '请输入预期收益'; return }
  if (!category.value) { errorMsg.value = '请选择分类'; return }
  if (!content.value.trim()) { errorMsg.value = '请输入详细内容'; return }

  loading.value = true
  try {
    const res = await createYangmao({
      title: title.value.trim(),
      earnings: earnings.value.trim(),
      category: category.value,
      content: content.value.trim(),
      cover_image: coverImage.value.trim() || undefined,
      source_url: sourceUrl.value.trim() || undefined,
      difficulty: difficulty.value,
    })
    if (res.code === 0) {
      success.value = true
    } else {
      errorMsg.value = res.message
    }
  } catch {
    errorMsg.value = '提交失败，请重试'
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <div class="publish-page">
    <div v-if="success" class="success-card">
      <svg width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="#22c55e" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
        <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/>
        <polyline points="22 4 12 14.01 9 11.01"/>
      </svg>
      <h2>提交成功</h2>
      <p>你的羊毛信息已提交，等待管理员审核</p>
      <div class="success-actions">
        <button class="btn btn-primary" @click="success = false">继续发布</button>
        <router-link to="/" class="btn btn-outline">返回首页</router-link>
      </div>
    </div>

    <template v-else>
      <div class="form-card">
        <div v-if="errorMsg" class="error-msg">{{ errorMsg }}</div>

        <div class="form-group">
          <label>标题 <span class="required">*</span></label>
          <input v-model="title" type="text" placeholder="简洁描述这个羊毛信息" maxlength="100" />
        </div>

        <div class="form-row">
          <div class="form-group">
            <label>预期收益 <span class="required">*</span></label>
            <input v-model="earnings" type="text" placeholder="如：5~20元、免费" />
          </div>
          <div class="form-group">
            <label>分类 <span class="required">*</span></label>
            <select v-model="category">
              <option value="">请选择分类</option>
              <option v-for="cat in categoryOptions" :key="cat" :value="cat">{{ cat }}</option>
            </select>
          </div>
        </div>

        <div class="form-row">
          <div class="form-group">
            <label>难度</label>
            <select v-model="difficulty">
              <option v-for="opt in difficultyOptions" :key="opt.value" :value="opt.value">{{ opt.label }}</option>
            </select>
          </div>
          <div class="form-group">
            <label>封面图（可选）</label>
            <div class="cover-upload">
              <div v-if="coverPreview || coverImage" class="cover-preview">
                <img :src="coverPreview || coverImage" alt="封面预览" />
                <div v-if="uploadingCover" class="cover-uploading">
                  <div class="spinner-small"></div>
                  <span>上传中...</span>
                </div>
                <button v-else class="cover-remove" @click="removeCover">&times;</button>
              </div>
              <div v-else class="cover-trigger" @click="triggerCoverInput">
                <svg width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="#999" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                  <rect x="3" y="3" width="18" height="18" rx="2" ry="2"/>
                  <circle cx="8.5" cy="8.5" r="1.5"/>
                  <polyline points="21 15 16 10 5 21"/>
                </svg>
                <span>点击上传封面图</span>
                <span class="upload-hint">jpg/png/webp, &lt;2MB</span>
              </div>
              <input ref="coverFileInput" type="file" accept="image/jpeg,image/png,image/webp,image/gif" class="visually-hidden-input" @change="handleCoverChange" />
            </div>
          </div>
        </div>

        <div class="form-group">
          <label>来源链接（可选）</label>
          <input v-model="sourceUrl" type="text" placeholder="https://..." />
        </div>

        <div class="form-group">
          <label>详细内容 <span class="required">*</span></label>
          <div class="editor-toolbar">
            <button type="button" class="toolbar-btn" title="插入图片" @click="triggerContentImageInput" :disabled="uploadingContent">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <rect x="3" y="3" width="18" height="18" rx="2" ry="2"/>
                <circle cx="8.5" cy="8.5" r="1.5"/>
                <polyline points="21 15 16 10 5 21"/>
              </svg>
              <span v-if="uploadingContent">上传中...</span>
              <span v-else>插入图片</span>
            </button>
            <button type="button" class="toolbar-btn" title="插入粗体" @click="insertTextAtCursor('**粗体文字**')">
              <strong>B</strong>
            </button>
            <button type="button" class="toolbar-btn" title="插入链接" @click="insertTextAtCursor('[链接文字](https://)')">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <path d="M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71"/>
                <path d="M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71"/>
              </svg>
            </button>
            <span v-if="contentStatus" class="toolbar-status">{{ contentStatus }}</span>
          </div>
          <textarea ref="contentTextarea" v-model="content" rows="10" placeholder="详细描述操作步骤、注意事项等...&#10;&#10;支持 Markdown 语法，可直接粘贴图片链接"></textarea>
          <input ref="contentFileInput" id="content-file-input" type="file" accept="image/jpeg,image/png,image/webp,image/gif" class="visually-hidden-input" @change="handleContentImageChange" />
        </div>

        <button class="btn btn-submit btn-block" :disabled="loading" @click="handleSubmit">
          {{ loading ? '提交中...' : '提交审核' }}
        </button>
      </div>
    </template>
  </div>
</template>

<style scoped>
.publish-page {
  max-width: 700px;
  margin: 0 auto;
  padding: 0 0 40px;
}

.page-title {
  display: none;
}

.page-desc {
  display: none;
}

.form-card {
  background: #fff;
  border-radius: 16px;
  padding: 32px;
  border: 1px solid #f0f0f0;
}

.error-msg {
  padding: 10px 14px;
  background: #fef2f2;
  border: 1px solid #fecaca;
  border-radius: 8px;
  color: #dc2626;
  font-size: 13px;
  margin-bottom: 16px;
}

.form-group {
  margin-bottom: 18px;
  flex: 1;
}

.form-group label {
  display: block;
  font-size: 13px;
  font-weight: 600;
  color: #333;
  margin-bottom: 6px;
}

.required {
  color: #ef4444;
}

.form-group input,
.form-group select,
.form-group textarea {
  width: 100%;
  padding: 10px 14px;
  border: 1px solid #e0e0e0;
  border-radius: 10px;
  font-size: 14px;
  outline: none;
  transition: border-color 0.2s;
  background: #fff;
  box-sizing: border-box;
}

.form-group textarea {
  resize: vertical;
  line-height: 1.6;
  border-top-left-radius: 0;
  border-top-right-radius: 0;
  min-height: 200px;
}

.form-group input:focus,
.form-group select:focus,
.form-group textarea:focus {
  border-color: #1a1a1a;
}

.form-row {
  display: flex;
  gap: 16px;
}

.btn-block {
  width: 100%;
  padding: 12px;
  font-size: 15px;
  margin-top: 8px;
}

.btn-submit {
  background: #55BB8A;
  color: #fff;
  border: none;
  transition: all 0.2s;
}

.btn-submit:hover:not(:disabled) {
  background: #4AA87A;
}

.btn-submit:disabled {
  background: #d0d0d0;
  cursor: not-allowed;
}

.editor-toolbar {
  display: flex;
  gap: 2px;
  padding: 6px 10px;
  background: #f8f8f8;
  border: 1px solid #e0e0e0;
  border-bottom: none;
  border-radius: 10px 10px 0 0;
}

.toolbar-btn {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  padding: 4px 10px;
  border: none;
  background: none;
  border-radius: 6px;
  cursor: pointer;
  font-size: 13px;
  color: #555;
  transition: all 0.15s;
}

.toolbar-btn:hover:not(:disabled) {
  background: #e8e8e8;
  color: #1a1a1a;
}

.toolbar-btn:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

.toolbar-btn strong {
  font-size: 14px;
}

.toolbar-status {
  margin-left: auto;
  font-size: 12px;
  padding: 2px 8px;
  border-radius: 4px;
  animation: fadeIn 0.2s;
  background: #fef3c7;
  color: #92400e;
}

.visually-hidden-input {
  position: absolute;
  left: -9999px;
  width: 1px;
  height: 1px;
  overflow: hidden;
  opacity: 0;
}

@keyframes fadeIn {
  from { opacity: 0; }
  to { opacity: 1; }
}

.cover-upload {
  width: 100%;
}

.cover-trigger {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 6px;
  border: 2px dashed #e0e0e0;
  border-radius: 10px;
  padding: 24px;
  cursor: pointer;
  transition: border-color 0.2s;
  color: #999;
  font-size: 13px;
}

.cover-trigger:hover {
  border-color: #1a1a1a;
  color: #1a1a1a;
}

.cover-trigger:hover svg {
  stroke: #1a1a1a;
}

.upload-hint {
  font-size: 11px;
  color: #bbb;
}

.cover-preview {
  position: relative;
  width: 100%;
  max-height: 200px;
  border-radius: 10px;
  overflow: hidden;
}

.cover-preview img {
  width: 100%;
  max-height: 200px;
  object-fit: cover;
  border-radius: 10px;
  display: block;
}

.cover-uploading {
  position: absolute;
  inset: 0;
  background: rgba(0,0,0,0.45);
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  color: #fff;
  font-size: 13px;
  border-radius: 10px;
}

.spinner-small {
  width: 18px;
  height: 18px;
  border: 2px solid rgba(255,255,255,0.3);
  border-top-color: #fff;
  border-radius: 50%;
  animation: spin 0.6s linear infinite;
}

@keyframes spin {
  to { transform: rotate(360deg); }
}

.cover-remove {
  position: absolute;
  top: 8px;
  right: 8px;
  width: 28px;
  height: 28px;
  border-radius: 50%;
  background: rgba(0,0,0,0.6);
  color: #fff;
  border: none;
  font-size: 18px;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  line-height: 1;
}

.success-card {
  text-align: center;
  background: #fff;
  border-radius: 16px;
  padding: 60px 32px;
  border: 1px solid #f0f0f0;
}

.success-card h2 {
  font-size: 20px;
  margin: 16px 0 8px;
  color: #22c55e;
}

.success-card p {
  color: #666;
  font-size: 14px;
  margin-bottom: 24px;
}

.success-actions {
  display: flex;
  gap: 12px;
  justify-content: center;
}

@media (max-width: 767px) {
  .publish-page {
    padding: 0 0 30px;
  }

  .form-card {
    padding: 20px 16px;
    border-radius: 0;
    border: none;
  }

  .form-row {
    flex-direction: column;
    gap: 0;
  }
}

@media (min-width: 768px) {
  .publish-page {
    max-width: 800px;
    margin: 0;
    padding: 0;
  }

  .form-card {
    padding: 36px;
    border-radius: 14px;
  }

  .form-group input,
  .form-group select {
    padding: 11px 16px;
  }

  .form-group textarea {
    min-height: 240px;
  }

  .btn-block {
    padding: 14px;
    font-size: 16px;
  }

  .success-card {
    padding: 80px 40px;
    border-radius: 14px;
  }

  .success-card h2 {
    font-size: 24px;
  }
}
</style>
