<script setup lang="ts">
import { ref, onMounted, computed } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import { getYangmaoList, deleteYangmao } from '@/api/yangmao'
import { getCheckinStatus, checkin } from '@/api/checkin'
import { uploadImage } from '@/api/upload'
import CheckinSuccessModal from '@/components/CheckinSuccessModal.vue'
import type { Yangmao } from '@/types'

const router = useRouter()
const authStore = useAuthStore()
const user = computed(() => authStore.user)
const myList = ref<Yangmao[]>([])
const loading = ref(false)
const activeTab = ref('all')
const avatarUploading = ref(false)
const avatarInput = ref<HTMLInputElement | null>(null)
const editMsg = ref('')
const editing = ref(false)

const checkinStreak = ref(0)
const checkinCheckedIn = ref(false)
const showCheckinModal = ref(false)
const checkinPoints = ref(0)

const tabs = [
  { key: 'all', label: '全部' },
  { key: 'pending', label: '待审核' },
  { key: 'approved', label: '已通过' },
  { key: 'rejected', label: '已驳回' },
]

const filteredList = computed(() => {
  if (activeTab.value === 'all') return myList.value
  return myList.value.filter(i => i.status === activeTab.value)
})

const stats = computed(() => ({
  total: myList.value.length,
  approved: myList.value.filter(i => i.status === 'approved').length,
  views: myList.value.reduce((sum, i) => sum + i.views, 0),
}))

function formatDate(dateStr: string) {
  if (!dateStr) return ''
  const d = new Date(dateStr + 'Z')
  const now = new Date()
  const diff = now.getTime() - d.getTime()
  const days = Math.floor(diff / 86400000)
  if (days === 0) return '今天'
  if (days === 1) return '昨天'
  if (days < 7) return `${days}天前`
  return dateStr.slice(0, 10)
}

async function loadMyYangmao() {
  loading.value = true
  try {
    const res = await getYangmaoList({ page: 1, size: 100, status: '' })
    if (res.code === 0 && res.data) {
      myList.value = res.data.list.filter(i => i.author_id === user.value?.id)
    }
  } finally {
    loading.value = false
  }
}

async function loadCheckinStatus() {
  try {
    const res = await getCheckinStatus()
    if (res.code === 0 && res.data) {
      checkinStreak.value = res.data.streak
      checkinCheckedIn.value = res.data.checkedIn
    }
  } catch (error) {
    console.error('Failed to load check-in status:', error)
  }
}

async function handleCheckin() {
  if (checkinCheckedIn.value) return

  try {
    const res = await checkin()
    if (res.code === 0 && res.data) {
      checkinCheckedIn.value = true
      checkinStreak.value = res.data.streak
      checkinPoints.value = res.data.pointsEarned
      if (authStore.user) {
        authStore.user.points = res.data.totalPoints
      }
      showCheckinModal.value = true
    }
  } catch (error: any) {
    alert(error.message || '签到失败')
  }
}

function goCheckin() {
  router.push('/checkin')
}

async function handleDelete(id: number) {
  if (!confirm('确定要删除这条信息吗？')) return
  const res = await deleteYangmao(id)
  if (res.code === 0) {
    myList.value = myList.value.filter(i => i.id !== id)
  }
}

function goDetail(id: number) {
  router.push(`/detail/${id}`)
}

function statusLabel(s: string) {
  return { pending: '待审核', approved: '已通过', rejected: '已驳回', expired: '已过期' }[s] || s
}

function triggerAvatarInput() {
  avatarInput.value?.click()
}

async function handleAvatarChange(e: Event) {
  const input = e.target as HTMLInputElement
  const file = input.files?.[0]
  if (!file) return

  if (file.size > 2 * 1024 * 1024) {
    editMsg.value = '图片大小不能超过 2MB'
    return
  }

  avatarUploading.value = true
  editMsg.value = ''
  try {
    const res = await uploadImage(file)
    if (res.code === 0 && res.data) {
      const updateRes = await updateProfile({ avatar: res.data.url }) as any
      if (updateRes.code === 0) {
        await authStore.fetchMe()
      } else {
        editMsg.value = updateRes.message
      }
    } else {
      editMsg.value = res.message || '上传失败'
    }
  } catch {
    editMsg.value = '上传失败，请重试'
  } finally {
    avatarUploading.value = false
    if (input) input.value = ''
  }
}

function updateProfile(data: any) {
  return fetch('/api/v1/auth/profile', {
    method: 'PUT',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${authStore.token}`,
    },
    body: JSON.stringify(data),
  }).then(res => res.json())
}

onMounted(() => {
  loadMyYangmao()
  loadCheckinStatus()
})
</script>

<template>
  <div class="profile-page">
    <div class="profile-card">
      <div class="profile-top">
        <div class="avatar-wrap" @click="triggerAvatarInput">
          <div class="avatar-ring">
            <img v-if="user?.avatar" :src="user.avatar" class="avatar-img" />
            <div v-else class="avatar-fb">{{ user?.username?.charAt(0) || '?' }}</div>
          </div>
          <div class="cam-badge">
            <svg v-if="avatarUploading" class="spin" width="10" height="10" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M21 12a9 9 0 1 1-6.219-8.56"/></svg>
            <svg v-else width="10" height="10" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M23 19a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4l2-3h6l2 3h4a2 2 0 0 1 2 2z"/><circle cx="12" cy="13" r="4"/></svg>
          </div>
          <input ref="avatarInput" type="file" accept="image/jpeg,image/png,image/webp" hidden @change="handleAvatarChange" />
        </div>

        <template v-if="!editing">
          <div class="info-col">
            <div class="name-row">
              <h2 class="uname">{{ user?.username }}</h2>
              <span class="badge">{{ user?.role === 'admin' ? '管理员' : '会员' }}</span>
            </div>
            <p class="uemail">{{ user?.email }}</p>
          </div>
          <button class="icon-btn" @click="router.push('/setting')">
            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1 0 2.83 2 2 0 0 1-2.83 0l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-2 2 2 2 0 0 1-2-2v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83 0 2 2 0 0 1 0-2.83l.06-.06A1.65 1.65 0 0 0 4.68 15a1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1-2-2 2 2 0 0 1 2-2h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 0-2.83 2 2 0 0 1 2.83 0l.06.06A1.65 1.65 0 0 0 9 4.68a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 2-2 2 2 0 0 1 2 2v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 0 2 2 0 0 1 0 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 2 2 2 2 0 0 1-2 2h-.09a1.65 1.65 0 0 0-1.51 1z"/></svg>
          </button>
        </template>
      </div>

      <div class="stats-bar">
        <div class="st">
          <span class="st-num">{{ user?.points || 0 }}</span>
          <span class="st-lbl">积分</span>
        </div>
        <div class="st-sep"></div>
        <div class="st">
          <span class="st-num">{{ stats.total }}</span>
          <span class="st-lbl">发布</span>
        </div>
        <div class="st-sep"></div>
        <div class="st">
          <span class="st-num">{{ stats.approved }}</span>
          <span class="st-lbl">通过</span>
        </div>
        <div class="st-sep"></div>
        <div class="st">
          <span class="st-num">{{ stats.views }}</span>
          <span class="st-lbl">浏览</span>
        </div>
      </div>

      <div class="checkin-card" @click="goCheckin">
        <div class="checkin-left">
          <img src="/icon/checkin.svg" alt="签到" class="checkin-icon" />
          <div class="checkin-info">
            <span class="checkin-title">每日签到</span>
            <span class="checkin-desc">连续签到{{ checkinStreak }}天，获得{{ user?.points || 0 }}积分</span>
          </div>
        </div>
        <div class="checkin-btn" :class="{ checked: checkinCheckedIn }" @click.stop="handleCheckin">
          {{ checkinCheckedIn ? '已签到' : '签到' }}
        </div>
      </div>
    </div>

    <div class="list-section">
      <div class="ls-head">
        <h3 class="ls-title">我的发布</h3>
        <span class="ls-count">{{ filteredList.length }} 条</span>
      </div>

      <div class="ls-tabs">
        <button
          v-for="tab in tabs"
          :key="tab.key"
          class="ls-tab"
          :class="{ active: activeTab === tab.key }"
          @click="activeTab = tab.key"
        >{{ tab.label }}</button>
      </div>

      <div v-if="loading && myList.length === 0" class="loading">
        <div class="spinner"></div>
      </div>

      <div v-else-if="filteredList.length === 0" class="empty">
        <svg width="44" height="44" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1" stroke-linecap="round" stroke-linejoin="round"><path d="M17.5 19H9a7 7 0 1 1 6.71-9h1.79a4.5 4.5 0 1 1 0 9Z"/></svg>
        <p class="empty-t">还没有发布内容</p>
        <p class="empty-s">快来发布第一条优惠信息吧~</p>
        <button class="empty-btn" @click="router.push('/publish')">去发布</button>
      </div>

      <div v-else class="post-list">
        <div v-for="item in filteredList" :key="item.id" class="post" @click="goDetail(item.id)">
          <div class="post-body">
            <div class="post-hd">
              <span class="post-title">{{ item.title }}</span>
              <span :class="['post-st', 'st-' + item.status]">{{ statusLabel(item.status) }}</span>
            </div>
            <div class="post-earn">{{ item.earnings }}</div>
            <div class="post-meta">
              <span class="post-cat">{{ item.category }}</span>
              <svg width="11" height="11" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>
              <span>{{ item.views }}</span>
              <span class="dot"></span>
              <span>{{ formatDate(item.created_at) }}</span>
            </div>
            <p v-if="item.status === 'rejected' && item.reject_reason" class="post-reason">
              {{ item.reject_reason }}
            </p>
          </div>
          <button v-if="item.status === 'pending' || item.status === 'rejected'" class="post-del" @click.stop="handleDelete(item.id)">
            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 6h18M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6M8 6V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/></svg>
          </button>
        </div>
      </div>
    </div>

    <CheckinSuccessModal
      v-model:show="showCheckinModal"
      :points="checkinPoints"
      :streak="checkinStreak"
      :totalPoints="user?.points || 0"
    />
  </div>
</template>

<style scoped>
.profile-page {
  min-height: 100vh;
  padding: 12px 12px 24px;
  background: #f5f5f5;
}

.profile-card {
  background: #fff;
  border-radius: 16px;
  padding: 20px;
  margin-bottom: 10px;
  box-shadow: 0 1px 4px rgba(0, 0, 0, 0.04);
}

.profile-top {
  display: flex;
  align-items: center;
  gap: 14px;
}

.avatar-wrap {
  position: relative;
  flex-shrink: 0;
  cursor: pointer;
}

.avatar-ring {
  width: 60px;
  height: 60px;
  border-radius: 50%;
  overflow: hidden;
  background: #f0f0f0;
}

.avatar-img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
}

.avatar-fb {
  width: 100%;
  height: 100%;
  background: linear-gradient(135deg, #e0e0e0, #bdbdbd);
  color: #fff;
  font-size: 24px;
  font-weight: 700;
  display: flex;
  align-items: center;
  justify-content: center;
}

.cam-badge {
  position: absolute;
  right: -2px;
  bottom: -2px;
  width: 22px;
  height: 22px;
  border-radius: 50%;
  background: #fff;
  box-shadow: 0 1px 4px rgba(0, 0, 0, 0.12);
  display: flex;
  align-items: center;
  justify-content: center;
  color: #888;
}

.spin {
  animation: spin 0.7s linear infinite;
}

@keyframes spin {
  to { transform: rotate(360deg); }
}

.info-col {
  flex: 1;
  min-width: 0;
}

.name-row {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 3px;
}

.uname {
  margin: 0;
  font-size: 18px;
  font-weight: 700;
  color: #1a1a1a;
}

.badge {
  padding: 2px 8px;
  border-radius: 10px;
  font-size: 11px;
  font-weight: 500;
  background: #f0f7ff;
  color: #1989fa;
}

.uemail {
  margin: 0;
  font-size: 13px;
  color: #999;
}

.icon-btn {
  width: 36px;
  height: 36px;
  border-radius: 50%;
  border: none;
  background: #f5f5f5;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  color: #666;
  flex-shrink: 0;
}

.stats-bar {
  display: flex;
  justify-content: space-around;
  margin-top: 18px;
  padding-top: 16px;
  border-top: 1px solid #f0f0f0;
}

.st {
  display: flex;
  flex-direction: column;
  align-items: center;
}

.st-num {
  font-size: 20px;
  font-weight: 700;
  color: #1a1a1a;
}

.st-lbl {
  font-size: 12px;
  color: #999;
  margin-top: 2px;
}

.st-sep {
  width: 1px;
  height: 28px;
  background: #f0f0f0;
  margin-top: 4px;
}

.checkin-card {
  margin-top: 14px;
  background: linear-gradient(135deg, #55bb8a, #7dd3a4);
  border-radius: 12px;
  padding: 14px 16px;
  display: flex;
  align-items: center;
  justify-content: space-between;
  cursor: pointer;
}

.checkin-left {
  display: flex;
  align-items: center;
  gap: 12px;
}

.checkin-icon {
  width: 36px;
  height: 36px;
}

.checkin-info {
  display: flex;
  flex-direction: column;
}

.checkin-title {
  font-size: 15px;
  font-weight: 600;
  color: #fff;
}

.checkin-desc {
  font-size: 12px;
  color: rgba(255, 255, 255, 0.85);
  margin-top: 2px;
}

.checkin-btn {
  padding: 8px 20px;
  background: #fff;
  color: #55bb8a;
  border-radius: 20px;
  border: none;
  font-size: 14px;
  font-weight: 600;
  cursor: pointer;
}

.checkin-btn.checked {
  background: rgba(255, 255, 255, 0.35);
  color: #fff;
}

.list-section {
  background: #fff;
  border-radius: 16px;
  padding: 16px;
  box-shadow: 0 1px 4px rgba(0, 0, 0, 0.04);
}

.ls-head {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 12px;
}

.ls-title {
  margin: 0;
  font-size: 16px;
  font-weight: 700;
  color: #1a1a1a;
}

.ls-count {
  font-size: 13px;
  color: #999;
}

.ls-tabs {
  display: flex;
  gap: 4px;
  margin-bottom: 16px;
  background: #f5f5f5;
  padding: 4px;
  border-radius: 8px;
}

.ls-tab {
  flex: 1;
  padding: 8px 0;
  border: none;
  background: transparent;
  border-radius: 6px;
  font-size: 13px;
  color: #666;
  cursor: pointer;
}

.ls-tab.active {
  background: #fff;
  color: #55bb8a;
  font-weight: 600;
  box-shadow: 0 1px 2px rgba(0, 0, 0, 0.05);
}

.loading {
  display: flex;
  justify-content: center;
  padding: 40px 0;
}

.spinner {
  width: 32px;
  height: 32px;
  border: 3px solid #e0e0e0;
  border-top-color: #55bb8a;
  border-radius: 50%;
  animation: spin 0.8s linear infinite;
}

.empty {
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 40px 0;
  color: #999;
}

.empty-t {
  margin: 12px 0 4px;
  font-size: 14px;
  color: #666;
}

.empty-s {
  margin: 0 0 16px;
  font-size: 13px;
  color: #999;
}

.empty-btn {
  padding: 10px 32px;
  border: none;
  background: #55BB8A;
  color: #fff;
  border-radius: 20px;
  font-size: 14px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.2s;
}

.empty-btn:hover {
  background: #4AA87A;
}

.post-list {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.post {
  display: flex;
  gap: 12px;
  padding: 14px;
  background: #fafafa;
  border-radius: 12px;
  cursor: pointer;
  transition: all 0.2s;
}

.post:hover {
  background: #f5f5f5;
}

.post-body {
  flex: 1;
  min-width: 0;
}

.post-hd {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 6px;
}

.post-title {
  font-size: 15px;
  font-weight: 600;
  color: #1a1a1a;
  flex: 1;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.post-st {
  padding: 2px 8px;
  border-radius: 10px;
  font-size: 11px;
  font-weight: 500;
  flex-shrink: 0;
}

.post-st.st-pending {
  background: #fff7e6;
  color: #faad14;
}

.post-st.st-approved {
  background: #f0fff4;
  color: #52c41a;
}

.post-st.st-rejected {
  background: #fff1f0;
  color: #ff4d4f;
}

.post-earn {
  font-size: 14px;
  font-weight: 600;
  color: #55bb8a;
  margin-bottom: 6px;
}

.post-meta {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 12px;
  color: #999;
}

.post-cat {
  color: #666;
}

.dot {
  width: 4px;
  height: 4px;
  border-radius: 50%;
  background: #ddd;
}

.post-reason {
  margin: 8px 0 0;
  padding: 8px 10px;
  background: #fff2f0;
  border-radius: 8px;
  font-size: 12px;
  color: #ff4d4f;
}

.post-del {
  width: 36px;
  height: 36px;
  border-radius: 50%;
  border: none;
  background: #fff1f0;
  color: #ff4d4f;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  flex-shrink: 0;
}
</style>