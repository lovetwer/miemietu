<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { showToast, showSuccessToast } from 'vant'
import { getYangmaoList } from '@/api/yangmao'
import { createGuide } from '@/api/guide'
import { useAuthStore } from '@/stores/auth'
import type { Yangmao } from '@/types'

const authStore = useAuthStore()
const list = ref<Yangmao[]>([])
const loading = ref(false)

const showForm = ref(false)
const title = ref('')
const earnings = ref('')
const content = ref('')
const coverImage = ref('')
const sourceUrl = ref('')
const difficulty = ref('easy')
const saving = ref(false)

const difficultyOptions = [
  { value: 'easy', label: '简单' },
  { value: 'medium', label: '中等' },
  { value: 'hard', label: '困难' },
]

async function loadData() {
  loading.value = true
  try {
    const res = await getYangmaoList({
      page: 1,
      size: 50,
      category: '攻略',
    })
    if (res.code === 0) {
      list.value = res.data.list
    }
  } finally {
    loading.value = false
  }
}

function openCreate() {
  title.value = ''; earnings.value = ''; content.value = ''
  coverImage.value = ''; sourceUrl.value = ''; difficulty.value = 'easy'
  showForm.value = true
}

async function handleSubmit() {
  if (!title.value.trim()) { showToast('请输入标题'); return }
  if (!earnings.value.trim()) { showToast('请输入预期收益'); return }
  if (!content.value.trim()) { showToast('请输入详细内容'); return }
  saving.value = true
  try {
    const res = await createGuide({
      title: title.value.trim(),
      earnings: earnings.value.trim(),
      content: content.value.trim(),
      cover_image: coverImage.value || undefined,
      source_url: sourceUrl.value || undefined,
      difficulty: difficulty.value,
    })
    if (res.code === 0) {
      showSuccessToast('发布成功')
      showForm.value = false
      loadData()
    } else {
      showToast(res.message || '发布失败')
    }
  } catch { showToast('网络错误') }
  finally { saving.value = false }
}

function goDetail(id: number) {
  window.location.href = `/detail/${id}`
}

function formatTime(dateStr: string) {
  const d = new Date(dateStr + 'Z')
  const now = new Date()
  const diff = Math.floor((now.getTime() - d.getTime()) / 60000)
  if (diff < 1) return '刚刚'
  if (diff < 60) return `${diff}分钟前`
  if (diff < 1440) return `${Math.floor(diff / 60)}小时前`
  return dateStr.slice(0, 10)
}

onMounted(loadData)
</script>

<template>
  <div class="guide-page">
    <div v-if="loading" class="loading">加载中...</div>

    <div v-else-if="list.length === 0" class="empty">
      <p>暂无攻略内容</p>
      <p class="hint">快来发布第一条攻略吧~</p>
    </div>

    <div v-else class="guide-list">
      <div
        v-for="item in list"
        :key="item.id"
        class="guide-card"
        @click="goDetail(item.id)"
      >
        <div class="card-cover" v-if="item.cover_image">
          <img :src="item.cover_image" :alt="item.title" />
        </div>
        <div class="card-body">
          <h3 class="card-title">{{ item.title }}</h3>
          <div class="card-earnings">{{ item.earnings }}</div>
          <div class="card-meta">
            <span>{{ item.author_name || '匿名' }}</span>
            <span>{{ formatTime(item.created_at) }}</span>
            <span>{{ item.views }}浏览</span>
          </div>
        </div>
      </div>
    </div>

    <!-- Admin publish FAB -->
    <button v-if="authStore.user?.role === 'admin'" class="fab" @click="openCreate">
      <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.5" stroke-linecap="round"><line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/></svg>
    </button>

    <!-- Create modal -->
    <div v-if="showForm" class="overlay" @click.self="showForm = false">
      <div class="modal">
        <div class="modal-hd">
          <h2>发布攻略</h2>
          <button class="close-btn" @click="showForm = false">&times;</button>
        </div>
        <div class="form-group">
          <label>标题 <span class="req">*</span></label>
          <input v-model="title" type="text" placeholder="攻略标题" maxlength="100" />
        </div>
        <div class="form-row">
          <div class="form-group">
            <label>预期收益 <span class="req">*</span></label>
            <input v-model="earnings" type="text" placeholder="如：5~20元" />
          </div>
          <div class="form-group">
            <label>难度</label>
            <select v-model="difficulty">
              <option v-for="opt in difficultyOptions" :key="opt.value" :value="opt.value">{{ opt.label }}</option>
            </select>
          </div>
        </div>
        <div class="form-group">
          <label>封面图URL（选填）</label>
          <input v-model="coverImage" type="text" placeholder="https://..." />
        </div>
        <div class="form-group">
          <label>来源链接（选填）</label>
          <input v-model="sourceUrl" type="text" placeholder="https://..." />
        </div>
        <div class="form-group">
          <label>详细内容 <span class="req">*</span></label>
          <textarea v-model="content" rows="8" placeholder="详细描述攻略步骤..."></textarea>
        </div>
        <div class="modal-act">
          <button class="btn-cancel" @click="showForm = false">取消</button>
          <button class="btn-submit" :disabled="saving || !title.trim() || !earnings.trim() || !content.trim()" @click="handleSubmit">
            {{ saving ? '发布中...' : '发布' }}
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.guide-page {
  background: #f5f5f5;
  min-height: 100vh;
  padding-bottom: 60px;
}

.loading {
  text-align: center;
  padding: 60px 20px;
  color: #999;
}

.empty {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 80px 20px;
  color: #999;
  font-size: 14px;
}

.hint {
  font-size: 12px;
  color: #ccc;
  margin-top: 4px;
}

.guide-list {
  padding: 8px;
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.guide-card {
  background: #fff;
  border-radius: 12px;
  overflow: hidden;
  display: flex;
  cursor: pointer;
  transition: transform 0.2s;
}

.guide-card:active {
  transform: scale(0.98);
}

.card-cover {
  width: 120px;
  min-height: 90px;
  flex-shrink: 0;
  background: #f5f5f5;
}

.card-cover img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.card-body {
  flex: 1;
  padding: 10px 12px;
  display: flex;
  flex-direction: column;
  justify-content: center;
  gap: 4px;
  min-width: 0;
}

.card-title {
  font-size: 14px;
  font-weight: 500;
  color: #333;
  margin: 0;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
  line-height: 1.4;
}

.card-earnings {
  font-size: 13px;
  font-weight: 600;
  color: #1a1a1a;
}

.card-meta {
  display: flex;
  gap: 8px;
  font-size: 11px;
  color: #999;
}

@media (min-width: 768px) {
  .guide-page {
    background: transparent;
    max-width: 700px;
    margin: 0 auto;
    padding: 0;
  }
}

/* FAB */
.fab {
  position: fixed;
  bottom: 80px;
  right: 20px;
  width: 50px;
  height: 50px;
  border-radius: 50%;
  background: #55BB8A;
  border: none;
  display: flex;
  align-items: center;
  justify-content: center;
  box-shadow: 0 4px 12px rgba(85, 187, 138, 0.4);
  cursor: pointer;
  z-index: 100;
  transition: transform 0.2s;
}

.fab:active {
  transform: scale(0.9);
}

/* Modal */
.overlay {
  position: fixed;
  inset: 0;
  background: rgba(0,0,0,0.5);
  display: flex;
  align-items: flex-end;
  justify-content: center;
  z-index: 1000;
}

.modal {
  background: #fff;
  width: 100%;
  max-width: 500px;
  max-height: 85vh;
  border-radius: 16px 16px 0 0;
  padding: 20px;
  overflow-y: auto;
}

.modal-hd {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
}

.modal-hd h2 {
  font-size: 17px;
  font-weight: 700;
  margin: 0;
}

.close-btn {
  width: 30px;
  height: 30px;
  border: none;
  background: #f5f5f5;
  border-radius: 50%;
  font-size: 18px;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #666;
}

.form-group {
  margin-bottom: 14px;
}

.form-group label {
  display: block;
  font-size: 13px;
  font-weight: 600;
  color: #333;
  margin-bottom: 6px;
}

.req {
  color: #ef4444;
}

.form-group input,
.form-group select,
.form-group textarea {
  width: 100%;
  border: 1px solid #e2e8f0;
  border-radius: 10px;
  padding: 12px;
  font-size: 14px;
  background: #fff;
  box-sizing: border-box;
  outline: none;
}

.form-group input:focus,
.form-group select:focus,
.form-group textarea:focus {
  border-color: #55BB8A;
}

.form-group textarea {
  resize: none;
  line-height: 1.6;
}

.form-row {
  display: flex;
  gap: 12px;
}

.modal-act {
  display: flex;
  gap: 12px;
  margin-top: 16px;
}

.btn-cancel,
.btn-submit {
  flex: 1;
  padding: 14px;
  border-radius: 10px;
  font-size: 14px;
  cursor: pointer;
}

.btn-cancel {
  background: none;
  border: 1px solid #e2e8f0;
  color: #64748B;
}

.btn-submit {
  background: #55BB8A;
  border: none;
  color: #fff;
  font-weight: 600;
}

.btn-submit:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}
</style>
