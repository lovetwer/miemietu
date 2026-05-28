<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import { getMutualHelps } from '@/api/mutualHelps'

interface MutualHelp {
  id: number; user_id: number; platform: string; title: string;
  link_url: string; description: string; reward_points: number;
  max_proofs: number; status: string; views: number;
  completed_proofs: number; created_at: string;
  author_name?: string; author_avatar?: string;
}

const router = useRouter()
const authStore = useAuthStore()

const list = ref<MutualHelp[]>([])
const loading = ref(false)
const currentPlatform = ref('')
const platforms = ['', '拼多多', '支付宝', '京东', '美团', '其他']

const platformColors: Record<string, string> = {
  '拼多多': '#E74C3C', '支付宝': '#1677FF', '京东': '#E53935',
  '美团': '#FFCA28', '其他': '#55BB8A',
}

async function fetchList() {
  loading.value = true
  try {
    const res = await getMutualHelps({
      page: 1, size: 50,
      platform: currentPlatform.value || undefined,
      status: 'open',
    })
    if (res.code === 0 && res.data) {
      list.value = (res.data as any).list || []
    }
  } finally {
    loading.value = false
  }
}

function selectPlatform(p: string) {
  currentPlatform.value = p
  fetchList()
}

function formatTime(dateStr: string) {
  const date = new Date(dateStr + 'Z')
  const now = new Date()
  const diff = now.getTime() - date.getTime()
  const minutes = Math.floor(diff / 60000)
  if (minutes < 1) return '刚刚'
  if (minutes < 60) return `${minutes}分钟前`
  const hours = Math.floor(minutes / 60)
  if (hours < 24) return `${hours}小时前`
  const days = Math.floor(hours / 24)
  if (days < 30) return `${days}天前`
  return dateStr.slice(0, 10)
}

function goDetail(id: number) {
  router.push(`/help/${id}`)
}

function goCreate() {
  if (!authStore.isLoggedIn) {
    router.push({ name: 'login', query: { redirect: '/help' } })
    return
  }
  router.push('/help/create')
}

onMounted(fetchList)
</script>

<template>
  <div class="help-page">
    <div class="page-header">
      <h2>平台互助</h2>
      <button class="create-btn" @click="goCreate">+ 发布</button>
    </div>

    <div class="platform-tabs">
      <span
        v-for="p in platforms"
        :key="p"
        class="tab"
        :class="{ active: currentPlatform === p }"
        @click="selectPlatform(p)"
      >{{ p || '全部' }}</span>
    </div>

    <div v-if="loading" class="loading">
      <div class="spinner"></div>
    </div>

    <div v-else-if="list.length === 0" class="empty">
      <svg width="56" height="56" viewBox="0 0 24 24" fill="none" stroke="#ccc" stroke-width="1.5">
        <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/>
        <circle cx="9" cy="7" r="4"/>
        <line x1="19" y1="8" x2="19" y2="14"/>
        <line x1="22" y1="11" x2="16" y2="11"/>
      </svg>
      <p>暂无互助信息，快来发布吧</p>
    </div>

    <div v-else class="card-list">
      <div
        v-for="item in list"
        :key="item.id"
        class="help-card"
        @click="goDetail(item.id)"
      >
        <div class="card-top">
          <span class="platform-tag" :style="{ color: platformColors[item.platform] || '#55BB8A', background: (platformColors[item.platform] || '#55BB8A') + '18' }">
            {{ item.platform }}
          </span>
          <span class="card-title">{{ item.title }}</span>
          <span class="reward-tag" :class="{ free: item.reward_points === 0 }">
            {{ item.reward_points === 0 ? '免费' : item.reward_points + '积分' }}
          </span>
        </div>
        <p v-if="item.description" class="card-desc">{{ item.description }}</p>
        <div class="card-meta">
          <span class="author">{{ item.author_name || '匿名' }}</span>
          <span class="meta-item">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/></svg>
            {{ item.completed_proofs }}/{{ item.max_proofs }}
          </span>
          <span class="meta-item">{{ formatTime(item.created_at) }}</span>
        </div>
      </div>
    </div>

    <button class="fab" @click="goCreate">+</button>
  </div>
</template>

<style scoped>
.help-page {
  background: #f5f5f5;
  min-height: 100vh;
  padding-bottom: 80px;
}

.page-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 16px;
  background: #fff;
}

.page-header h2 {
  font-size: 18px;
  font-weight: 700;
  margin: 0;
}

.create-btn {
  background: #55BB8A;
  color: #fff;
  border: none;
  padding: 6px 16px;
  border-radius: 6px;
  font-size: 13px;
  cursor: pointer;
}

.platform-tabs {
  display: flex;
  background: #fff;
  padding: 0 8px;
  border-bottom: 1px solid #f0f0f0;
  overflow-x: auto;
  scrollbar-width: none;
}

.platform-tabs::-webkit-scrollbar { display: none; }

.tab {
  padding: 12px 16px;
  font-size: 14px;
  color: #666;
  cursor: pointer;
  white-space: nowrap;
  transition: color 0.2s;
}

.tab.active {
  color: #55BB8A;
  font-weight: 600;
}

.card-list {
  padding: 12px;
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.help-card {
  background: #fff;
  border-radius: 12px;
  padding: 14px;
  cursor: pointer;
  transition: transform 0.2s, box-shadow 0.2s;
  box-shadow: 0 1px 4px rgba(0,0,0,0.04);
}

.help-card:active {
  transform: scale(0.98);
}

.card-top {
  display: flex;
  align-items: center;
  gap: 8px;
}

.platform-tag {
  padding: 2px 8px;
  border-radius: 4px;
  font-size: 11px;
  font-weight: 600;
  flex-shrink: 0;
}

.card-title {
  flex: 1;
  font-size: 15px;
  font-weight: 600;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.reward-tag {
  padding: 3px 10px;
  border-radius: 12px;
  font-size: 12px;
  font-weight: 600;
  color: #FF9800;
  background: #FF980018;
  flex-shrink: 0;
}

.reward-tag.free {
  color: #55BB8A;
  background: #55BB8A18;
}

.card-desc {
  font-size: 13px;
  color: #666;
  margin: 8px 0 0;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.card-meta {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-top: 10px;
  font-size: 12px;
  color: #999;
}

.meta-item {
  display: flex;
  align-items: center;
  gap: 4px;
}

.fab {
  position: fixed;
  bottom: 90px;
  right: 20px;
  width: 50px;
  height: 50px;
  border-radius: 50%;
  background: #55BB8A;
  color: #fff;
  border: none;
  font-size: 24px;
  cursor: pointer;
  box-shadow: 0 4px 12px rgba(85, 187, 138, 0.4);
  z-index: 100;
}

.loading {
  display: flex;
  justify-content: center;
  padding: 60px 0;
}

.spinner {
  width: 28px;
  height: 28px;
  border: 3px solid #eee;
  border-top-color: #55BB8A;
  border-radius: 50%;
  animation: spin 0.6s linear infinite;
}

@keyframes spin { to { transform: rotate(360deg); } }

.empty {
  text-align: center;
  padding: 60px 20px;
  color: #999;
}

.empty p {
  margin-top: 12px;
  font-size: 14px;
}

@media (min-width: 768px) {
  .help-page {
    background: transparent;
    max-width: 700px;
    margin: 0 auto;
  }
  .page-header { display: none; }
  .card-list {
    display: grid;
    grid-template-columns: repeat(2, 1fr);
  }
}
</style>
