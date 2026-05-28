<script setup lang="ts">
import { ref, onMounted, computed } from 'vue'
import { useRouter } from 'vue-router'
import { getInviteCode, getMyInvitations } from '@/api/invite'
import { useAuthStore } from '@/stores/auth'

const router = useRouter()
const authStore = useAuthStore()
const isLoggedIn = computed(() => authStore.isLoggedIn)

const inviteCode = ref('')
const totalInvited = ref(0)
const totalPoints = ref(0)
const inviteList = ref<any[]>([])
const loading = ref(false)
const codeCopied = ref(false)
const linkCopied = ref(false)

onMounted(async () => {
  if (!isLoggedIn.value) {
    loading.value = false
    return
  }
  loading.value = true
  try {
    const [codeRes, listRes] = await Promise.all([
      getInviteCode(),
      getMyInvitations(),
    ])
    if (codeRes.code === 0 && codeRes.data) {
      inviteCode.value = codeRes.data.invite_code || ''
      totalInvited.value = codeRes.data.total_invited || 0
      totalPoints.value = codeRes.data.points || 0
    }
    if (listRes.code === 0 && listRes.data) {
      inviteList.value = listRes.data || []
    }
  } catch (e) {
    console.error(e)
  } finally {
    loading.value = false
  }
})

function copyInviteCode() {
  if (!inviteCode.value) return
  navigator.clipboard.writeText(inviteCode.value)
  codeCopied.value = true
  setTimeout(() => codeCopied.value = false, 2000)
}

function copyInviteLink() {
  if (!inviteCode.value) return
  const link = `https://miemietu.800820882.xyz/register?code=${inviteCode.value}`
  navigator.clipboard.writeText(link)
  linkCopied.value = true
  setTimeout(() => linkCopied.value = false, 2000)
}

function formatDate(dateStr: string) {
  if (!dateStr) return ''
  const date = new Date(dateStr)
  return `${date.getFullYear()}/${String(date.getMonth() + 1).padStart(2, '0')}/${String(date.getDate()).padStart(2, '0')}`
}
</script>

<template>
  <div class="invite-page">
    <!-- Hero -->
    <div class="invite-hero">
      <div class="hero-icon">
        <svg width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="white" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round">
          <rect x="3" y="8" width="18" height="4" rx="1"/>
          <path d="M12 8v13"/>
          <path d="M19 12v7a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2v-7"/>
          <circle cx="12" cy="5" r="3"/>
        </svg>
      </div>
      <h2>邀请好友，共享福利</h2>
      <p>每邀请一位好友注册，双方各得 100 积分</p>
    </div>

    <!-- Invite Card -->
    <div class="invite-card">
      <div v-if="!isLoggedIn" class="login-tip">
        <svg width="40" height="40" viewBox="0 0 24 24" fill="none" stroke="#ccc" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round">
          <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/>
          <circle cx="12" cy="7" r="4"/>
        </svg>
        <p>登录后即可查看您的专属邀请码</p>
        <button class="login-btn" @click="router.push('/login')">去登录</button>
      </div>

      <template v-else>
        <div class="card-header">
          <div class="header-icon">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#55BB8A" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
              <rect x="2" y="7" width="20" height="14" rx="2" ry="2"/>
              <path d="M16 21V5a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v16"/>
            </svg>
          </div>
          <span class="header-title">我的邀请码</span>
        </div>

        <div class="code-box">
          <span class="code-text">{{ inviteCode || '--------' }}</span>
          <button v-if="inviteCode" class="copy-btn" :class="{ copied: codeCopied }" @click="copyInviteCode">
            <svg v-if="!codeCopied" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
              <rect x="9" y="9" width="13" height="13" rx="2" ry="2"/>
              <path d="M5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1"/>
            </svg>
            <svg v-else width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
              <polyline points="20 6 9 17 4 12"/>
            </svg>
            {{ codeCopied ? '已复制' : '复制' }}
          </button>
        </div>

        <div v-if="inviteCode" class="link-box" @click="copyInviteLink">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#999" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71"/>
            <path d="M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71"/>
          </svg>
          <span class="link-text">https://miemietu.800820882.xyz/register?code={{ inviteCode }}</span>
          <span class="link-copy-btn" :class="{ copied: linkCopied }">{{ linkCopied ? '已复制' : '复制链接' }}</span>
        </div>

        <div class="stats-row">
          <div class="stat-item">
            <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#55BB8A" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round">
              <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/>
              <circle cx="9" cy="7" r="4"/>
              <path d="M23 21v-2a4 4 0 0 0-3-3.87"/>
              <path d="M16 3.13a4 4 0 0 1 0 7.75"/>
            </svg>
            <span class="stat-value">{{ totalInvited }}</span>
            <span class="stat-label">已邀请</span>
          </div>
          <div class="stat-item">
            <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#55BB8A" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round">
              <polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/>
            </svg>
            <span class="stat-value">{{ totalPoints }}</span>
            <span class="stat-label">累计积分</span>
          </div>
        </div>
      </template>
    </div>

    <!-- Invite List -->
    <div class="list-card">
      <div class="card-header">
        <div class="header-icon">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#55BB8A" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <circle cx="12" cy="12" r="10"/>
            <polyline points="12 6 12 12 16 14"/>
          </svg>
        </div>
        <span class="header-title">邀请记录</span>
      </div>

      <div v-if="loading" class="loading">
        <div class="spinner"></div>
      </div>

      <div v-else-if="inviteList.length === 0" class="empty-state">
        <div class="empty-icon">
          <svg width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="#ccc" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round">
            <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/>
            <circle cx="9" cy="7" r="4"/>
            <path d="M23 21v-2a4 4 0 0 0-3-3.87"/>
            <path d="M16 3.13a4 4 0 0 1 0 7.75"/>
          </svg>
        </div>
        <p class="empty-title">暂无邀请记录</p>
        <p class="empty-desc">分享邀请码给好友，一起赚积分</p>
      </div>

      <div v-else class="invite-list">
        <div v-for="item in inviteList" :key="item.id" class="invite-item">
          <div class="avatar">
            {{ item.invitee_name ? item.invitee_name.charAt(0).toUpperCase() : '?' }}
          </div>
          <div class="invite-info">
            <span class="invite-name">{{ item.invitee_name || '用户' }}</span>
            <span class="invite-date">{{ formatDate(item.created_at) }}</span>
          </div>
          <span class="points-badge">+{{ item.points_reward || 0 }}</span>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.invite-page {
  min-height: 100vh;
  background: #f5f5f5;
  padding-bottom: 40px;
}

.invite-hero {
  text-align: center;
  padding: 20px 20px 28px;
  background: linear-gradient(135deg, #55BB8A 0%, #7DD3A4 100%);
}

.hero-icon {
  width: 48px;
  height: 48px;
  margin: 0 auto 10px;
  background: rgba(255,255,255,0.2);
  border-radius: 14px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.invite-hero h2 {
  font-size: 18px;
  font-weight: 700;
  color: #fff;
  margin: 0 0 6px;
}

.invite-hero p {
  font-size: 12px;
  color: rgba(255,255,255,0.9);
  margin: 0;
  font-weight: 500;
  display: inline-block;
  padding: 4px 12px;
  background: rgba(255,255,255,0.2);
  border-radius: 16px;
}

.invite-card {
  margin: -16px 16px 0;
  background: #fff;
  border-radius: 16px;
  padding: 20px;
  box-shadow: 0 4px 16px rgba(0,0,0,0.06);
}

.login-tip {
  text-align: center;
  padding: 32px 20px;
}

.login-tip svg {
  margin: 0 auto 12px;
  display: block;
}

.login-tip p {
  font-size: 14px;
  color: #999;
  margin: 0 0 16px;
}

.login-btn {
  padding: 8px 24px;
  background: #55BB8A;
  color: #fff;
  border: none;
  border-radius: 8px;
  font-size: 14px;
  font-weight: 500;
  cursor: pointer;
  transition: background 0.2s;
}

.login-btn:hover {
  background: #4aa87a;
}

.list-card {
  margin: 12px 16px 0;
  background: #fff;
  border-radius: 16px;
  padding: 20px;
  box-shadow: 0 2px 12px rgba(0,0,0,0.04);
}

.card-header {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 16px;
}

.header-icon {
  width: 36px;
  height: 36px;
  background: #E8F5E9;
  border-radius: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.header-title {
  font-size: 15px;
  font-weight: 600;
  color: #1a1a1a;
}

.code-box {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 18px 20px;
  background: #F8FBF9;
  border: 1px solid #E8F0EC;
  border-radius: 12px;
  gap: 12px;
}

.code-text {
  font-size: 26px;
  font-weight: 700;
  color: #1a1a1a;
  letter-spacing: 4px;
  font-family: monospace;
}

.copy-btn {
  display: flex;
  align-items: center;
  gap: 4px;
  padding: 8px 16px;
  background: #55BB8A;
  color: #fff;
  border: none;
  border-radius: 8px;
  font-size: 13px;
  font-weight: 500;
  cursor: pointer;
  transition: background 0.2s;
  white-space: nowrap;
  flex-shrink: 0;
}

.copy-btn.copied {
  background: #1a1a1a;
}

.link-box {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-top: 12px;
  padding: 12px 16px;
  background: #f5f5f5;
  border-radius: 10px;
  cursor: pointer;
}

.link-text {
  flex: 1;
  font-size: 12px;
  color: #999;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.link-copy-btn {
  padding: 4px 10px;
  background: #55BB8A;
  color: #fff;
  border-radius: 6px;
  font-size: 11px;
  font-weight: 500;
  white-space: nowrap;
  flex-shrink: 0;
}

.link-copy-btn.copied {
  background: #1a1a1a;
}

.stats-row {
  display: flex;
  gap: 12px;
  margin-top: 20px;
}

.stat-item {
  flex: 1;
  text-align: center;
  padding: 16px;
  background: #F8FBF9;
  border: 1px solid #E8F0EC;
  border-radius: 12px;
}

.stat-item svg {
  margin: 0 auto 8px;
  display: block;
}

.stat-value {
  display: block;
  font-size: 24px;
  font-weight: 700;
  color: #1a1a1a;
}

.stat-label {
  display: block;
  font-size: 12px;
  color: #999;
  margin-top: 2px;
}

.loading {
  text-align: center;
  padding: 32px;
}

.spinner {
  width: 24px;
  height: 24px;
  border: 2px solid #E8F5E9;
  border-top-color: #55BB8A;
  border-radius: 50%;
  animation: spin 0.8s linear infinite;
  margin: 0 auto;
}

@keyframes spin {
  to { transform: rotate(360deg); }
}

.empty-state {
  text-align: center;
  padding: 32px;
}

.empty-icon {
  width: 72px;
  height: 72px;
  background: #f5f5f5;
  border-radius: 24px;
  display: flex;
  align-items: center;
  justify-content: center;
  margin: 0 auto 12px;
}

.empty-title {
  font-size: 14px;
  color: #666;
  font-weight: 500;
  margin: 0 0 4px;
}

.empty-desc {
  font-size: 12px;
  color: #999;
  margin: 0;
}

.invite-list {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.invite-item {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 14px;
  background: #F8FBF9;
  border: 1px solid #E8F0EC;
  border-radius: 12px;
}

.avatar {
  width: 40px;
  height: 40px;
  background: #E8F5E9;
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 16px;
  font-weight: 700;
  color: #55BB8A;
  flex-shrink: 0;
}

.invite-info {
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 2px;
}

.invite-name {
  font-size: 14px;
  font-weight: 600;
  color: #1a1a1a;
}

.invite-date {
  font-size: 12px;
  color: #999;
}

.points-badge {
  padding: 4px 10px;
  background: #E8F5E9;
  border-radius: 12px;
  font-size: 13px;
  font-weight: 700;
  color: #55BB8A;
  flex-shrink: 0;
}

@media (min-width: 768px) {
  .invite-page {
    background: transparent;
    max-width: 700px;
    margin: 0 auto;
    padding: 0;
  }
}
</style>
