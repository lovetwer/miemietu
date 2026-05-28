<script setup lang="ts">
import { ref, onMounted, computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { getYangmaoDetail } from '@/api/yangmao'
import { createFeedback } from '@/api/feedback'
import { useAuthStore } from '@/stores/auth'
import type { Yangmao } from '@/types'

const route = useRoute()
const router = useRouter()
const authStore = useAuthStore()
const item = ref<Yangmao | null>(null)
const loading = ref(true)
const feedbackContent = ref('')
const feedbackRating = ref(5)
const submitting = ref(false)

const id = computed(() => Number(route.params.id))

async function loadData() {
  loading.value = true
  try {
    const res = await getYangmaoDetail(id.value)
    if (res.code === 0) {
      item.value = res.data
    }
  } finally {
    loading.value = false
  }
}

async function submitFeedback() {
  if (!feedbackContent.value.trim()) return
  if (!authStore.isLoggedIn) {
    router.push('/login')
    return
  }
  submitting.value = true
  try {
    const res = await createFeedback(id.value, {
      content: feedbackContent.value.trim(),
      rating: feedbackRating.value,
    })
    if (res.code === 0) {
      feedbackContent.value = ''
      feedbackRating.value = 5
      loadData()
    }
  } finally {
    submitting.value = false
  }
}

function renderContent(text: string): string {
  if (!text) return ''
  let html = text
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
  html = html.replace(/!\[([^\]]*)\]\(([^)]+)\)/g, '<img src="$2" alt="$1" style="max-width:100%;border-radius:8px;margin:8px 0" />')
  html = html.replace(/\n/g, '<br>')
  return html
}

function difficultyLabel(d: string) {
  return { easy: '简单', medium: '中等', hard: '困难' }[d] || d
}

function formatTime(dateStr: string) {
  const date = new Date(dateStr + 'Z')
  return date.toLocaleDateString('zh-CN', { year: 'numeric', month: 'long', day: 'numeric' })
}

function goBack() {
  router.back()
}

async function handleShare() {
  if (!item.value) return
  const y = item.value
  const shareData = {
    title: y.title,
    text: `${y.title} - ${y.earnings} · ${y.category}`,
    url: window.location.href,
  }

  if (navigator.share) {
    try {
      await navigator.share(shareData)
    } catch (err: any) {
      if (err.name !== 'AbortError') {
        copyLink()
      }
    }
  } else {
    copyLink()
  }
}

function copyLink() {
  const url = window.location.href
  try {
    if (navigator.clipboard && typeof navigator.clipboard.writeText === 'function') {
      navigator.clipboard.writeText(url).then(() => {
        alert('链接已复制到剪贴板，可以粘贴分享给好友')
      }).catch(() => fallbackCopy(url))
    } else {
      fallbackCopy(url)
    }
  } catch {
    fallbackCopy(url)
  }
}

function fallbackCopy(text: string) {
  const input = document.createElement('input')
  input.value = text
  document.body.appendChild(input)
  input.select()
  try {
    document.execCommand('copy')
    alert('链接已复制到剪贴板，可以粘贴分享给好友')
  } catch {
    alert('复制失败，请手动复制链接：' + text)
  }
  document.body.removeChild(input)
}

onMounted(loadData)
</script>

<template>
  <div class="detail-page">
    <div v-if="loading" class="loading-spinner"><div class="spinner"></div></div>

    <template v-else-if="item">
      <div class="detail-header">
        <div class="detail-title-row">
          <h1 class="detail-title">{{ item.title }}</h1>
          <button class="share-btn" @click="handleShare" title="分享">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
              <circle cx="18" cy="5" r="3"/>
              <circle cx="6" cy="12" r="3"/>
              <circle cx="18" cy="19" r="3"/>
              <line x1="8.59" y1="13.51" x2="15.42" y2="17.49"/>
              <line x1="15.41" y1="6.51" x2="8.59" y2="10.49"/>
            </svg>
          </button>
        </div>
        <div class="detail-tags">
          <span class="tag tag-earnings">{{ item.earnings }}</span>
          <span class="tag tag-category">{{ item.category }}</span>
          <span :class="['tag', 'tag-difficulty-' + item.difficulty]">{{ difficultyLabel(item.difficulty) }}</span>
        </div>
      </div>

      <div class="detail-cover" v-if="item.cover_image">
        <img :src="item.cover_image" :alt="item.title" />
      </div>

      <div class="detail-meta">
        <div class="meta-item">
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/>
          </svg>
          {{ item.author_name || '匿名' }}
        </div>
        <div class="meta-item">
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <rect width="18" height="18" x="3" y="4" rx="2" ry="2"/><path d="M16 2v4M8 2v4M3 10h18"/>
          </svg>
          {{ formatTime(item.created_at) }}
        </div>
        <div class="meta-item">
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M2 12s3-7 10-7 10 7 10 7-3 7-10 7-10-7-10-7Z"/><circle cx="12" cy="12" r="3"/>
          </svg>
          {{ item.views }} 浏览
        </div>
      </div>

      <div class="detail-content">
        <div class="content-text" v-html="renderContent(item.content)"></div>
      </div>

      <a v-if="item.source_url" :href="item.source_url" target="_blank" class="source-link">
        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
          <path d="M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71"/>
          <path d="M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71"/>
        </svg>
        查看原始链接
      </a>

      <!-- 反馈区 -->
      <div class="feedback-section">
        <h2 class="section-title">用户反馈 ({{ item.feedbacks?.length || 0 }})</h2>

        <div class="feedback-form" v-if="authStore.isLoggedIn">
          <div class="rating-row">
            <span class="rating-label">可信度评分：</span>
            <div class="rating-stars">
              <span
                v-for="i in 5"
                :key="i"
                class="star"
                :class="{ active: i <= feedbackRating }"
                @click="feedbackRating = i"
              >&#9733;</span>
            </div>
          </div>
          <textarea
            v-model="feedbackContent"
            class="feedback-textarea"
            placeholder="分享你的体验..."
            rows="3"
          ></textarea>
          <button class="btn btn-primary" :disabled="submitting || !feedbackContent.trim()" @click="submitFeedback">
            {{ submitting ? '提交中...' : '提交反馈' }}
          </button>
        </div>
        <div class="login-hint" v-else>
          <router-link to="/login">登录</router-link> 后可以提交反馈
        </div>

        <div class="feedback-list">
          <div v-for="fb in item.feedbacks" :key="fb.id" class="feedback-item">
            <div class="fb-header">
              <div class="fb-avatar">{{ (fb.username || '?').charAt(0) }}</div>
              <div class="fb-info">
                <span class="fb-name">{{ fb.username }}</span>
                <span class="fb-rating">
                  <span v-for="i in 5" :key="i" :class="i <= fb.rating ? 'star active' : 'star'">&#9733;</span>
                </span>
              </div>
              <span class="fb-time">{{ formatTime(fb.created_at) }}</span>
            </div>
            <p class="fb-content">{{ fb.content }}</p>
          </div>
          <div v-if="!item.feedbacks?.length" class="empty-feedback">暂无反馈，快来第一个分享体验吧</div>
        </div>
      </div>
    </template>
  </div>
</template>

<style scoped>
.detail-page {
  max-width: 800px;
  margin: 0 auto;
  padding: 0 0 40px;
}

.detail-header {
  margin-bottom: 20px;
}

.detail-title-row {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 12px;
  margin-bottom: 12px;
}

.detail-title {
  font-size: 24px;
  font-weight: 700;
  color: #1a1a2e;
  line-height: 1.4;
  margin: 0;
  flex: 1;
}

.share-btn {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 36px;
  height: 36px;
  background: #F8FAFC;
  border: none;
  border-radius: 50%;
  color: #94A3B8;
  cursor: pointer;
  transition: all 0.2s;
  flex-shrink: 0;
}

.share-btn:hover {
  background: #F0FDF4;
  color: #55BB8A;
}

.detail-tags {
  display: flex;
  gap: 8px;
  flex-wrap: wrap;
}

.detail-cover {
  border-radius: 12px;
  overflow: hidden;
  margin-bottom: 20px;
}

.detail-cover img {
  width: 100%;
  max-height: 400px;
  object-fit: cover;
}

.detail-meta {
  display: flex;
  gap: 20px;
  padding: 12px 0;
  border-bottom: 1px solid #f0f0f0;
  margin-bottom: 20px;
}

.meta-item {
  display: flex;
  align-items: center;
  gap: 4px;
  font-size: 13px;
  color: #999;
}

.detail-content {
  background: #fff;
  border-radius: 12px;
  padding: 24px;
  border: 1px solid #f0f0f0;
  margin-bottom: 20px;
}

.content-text {
  font-size: 15px;
  line-height: 1.8;
  color: #333;
}

.source-link {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  padding: 8px 16px;
  background: #fff;
  border: 1px solid #eee;
  border-radius: 8px;
  color: #1a1a1a;
  font-size: 14px;
  margin-bottom: 24px;
  transition: all 0.2s;
}

.source-link:hover {
  border-color: #1a1a1a;
  background: rgba(26, 26, 26, 0.04);
}

.feedback-section {
  background: #fff;
  border-radius: 12px;
  padding: 24px;
  border: 1px solid #f0f0f0;
}

.section-title {
  font-size: 16px;
  font-weight: 700;
  margin-bottom: 16px;
}

.feedback-form {
  margin-bottom: 20px;
  padding-bottom: 20px;
  border-bottom: 1px solid #f0f0f0;
}

.rating-row {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 10px;
}

.rating-label {
  font-size: 13px;
  color: #666;
}

.rating-stars {
  display: flex;
  gap: 4px;
}

.star {
  color: #ddd;
  cursor: pointer;
  font-size: 18px;
  transition: color 0.15s;
}

.star.active {
  color: #f59e0b;
}

.feedback-textarea {
  width: 100%;
  padding: 10px 14px;
  border: 1px solid #eee;
  border-radius: 8px;
  font-size: 14px;
  resize: vertical;
  margin-bottom: 10px;
  outline: none;
  transition: border-color 0.2s;
}

.feedback-textarea:focus {
  border-color: #1a1a1a;
}

.login-hint {
  padding: 16px;
  text-align: center;
  color: #999;
  font-size: 14px;
  margin-bottom: 16px;
  background: #fafafa;
  border-radius: 8px;
}

.login-hint a {
  color: #1a1a1a;
  font-weight: 600;
}

.feedback-item {
  padding: 14px 0;
  border-bottom: 1px solid #f5f5f5;
}

.feedback-item:last-child {
  border-bottom: none;
}

.fb-header {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 8px;
}

.fb-avatar {
  width: 32px;
  height: 32px;
  border-radius: 50%;
  background: linear-gradient(135deg, #1a1a1a, #444);
  color: #fff;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 13px;
  font-weight: 700;
  flex-shrink: 0;
}

.fb-info {
  flex: 1;
  display: flex;
  align-items: center;
  gap: 8px;
}

.fb-name {
  font-size: 14px;
  font-weight: 600;
  color: #333;
}

.fb-rating .star {
  font-size: 12px;
  cursor: default;
}

.fb-time {
  font-size: 12px;
  color: #999;
}

.fb-content {
  font-size: 14px;
  color: #555;
  line-height: 1.6;
  padding-left: 42px;
}

.empty-feedback {
  text-align: center;
  padding: 24px;
  color: #999;
  font-size: 14px;
}

@media (max-width: 767px) {
  .detail-page {
    padding: 0 16px 30px;
  }

  .detail-title {
    font-size: 20px;
  }

  .detail-content, .feedback-section {
    padding: 16px;
  }

  .fb-content {
    padding-left: 0;
    margin-top: 4px;
  }
}

@media (min-width: 768px) {
  .detail-page {
    max-width: 900px;
    padding: 0;
    margin: 0;
  }

  .detail-header {
    margin-bottom: 24px;
  }

  .detail-title {
    font-size: 28px;
  }

  .detail-cover {
    border-radius: 14px;
    margin-bottom: 24px;
  }

  .detail-cover img {
    max-height: 480px;
  }

  .detail-meta {
    gap: 24px;
    padding: 14px 0;
    margin-bottom: 24px;
  }

  .detail-content {
    padding: 32px;
    border-radius: 14px;
  }

  .content-text {
    font-size: 16px;
    line-height: 1.9;
  }

  .source-link {
    margin-bottom: 28px;
  }

  .feedback-section {
    padding: 28px;
    border-radius: 14px;
  }

  .section-title {
    font-size: 18px;
  }
}
</style>
