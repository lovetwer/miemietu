<script setup lang="ts">
import { ref, onMounted, onUnmounted, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { getYangmaoList } from '@/api/yangmao'
import { getHotActivities } from '@/api/hotActivities'
import { doCheckin, getCheckinStatus } from '@/api/checkin'
import { getPendingProofsCount } from '@/api/mutualHelps'
import { useAuthStore } from '@/stores/auth'
import CalendarRoller from '@/components/CalendarRoller.vue'
import type { Yangmao, HotActivity } from '@/types'

const route = useRoute()
const router = useRouter()
const authStore = useAuthStore()

const list = ref<Yangmao[]>([])
const total = ref(0)
const page = ref(1)
const loading = ref(false)
const keyword = ref((route.query.keyword as string) || '')
const category = ref((route.query.category as string) || '')

const categories = [
  { key: '', label: '推荐' },
  { key: '金融薅毛', label: '金融薅毛' },
  { key: '电商优惠', label: '电商优惠' },
  { key: '话费流量', label: '话费流量' },
  { key: '会员权益', label: '会员权益' },
  { key: '其他', label: '其他' },
]

const quickEntries = [
  {
    label: '每日签到',
    action: 'checkin',
    icon: '/icon/hometoola.png',
  },
  {
    label: '薅毛攻略',
    action: 'guide',
    icon: '/icon/hometoolb.png',
  },
  {
    label: '平台互助',
    action: 'help',
    icon: '/icon/hometoolc.png',
  },
  {
    label: '新人邀请',
    action: 'invite',
    icon: '/icon/hometoold.png',
  },
  {
    label: '客服帮助',
    action: 'support',
    icon: '/icon/hometoole.png',
  },
]

const checkedIn = ref(false)
const streak = ref(0)
const pendingProofsCount = ref(0)
const toastMsg = ref('')
const showToast = ref(false)
let toastTimer: ReturnType<typeof setTimeout> | null = null

async function checkCheckinStatus() {
  try {
    const res = await getCheckinStatus()
    if (res.code === 0 && res.data) {
      checkedIn.value = res.data.checkedIn
      streak.value = res.data.streak
    }
  } catch {}
}

async function loadPendingProofsCount() {
  if (!authStore.isLoggedIn) return
  try {
    const res = await getPendingProofsCount()
    if (res.code === 0 && res.data) {
      pendingProofsCount.value = (res.data as { count: number }).count || 0
    }
  } catch {}
}

async function handleCheckin() {
  try {
    const res = await doCheckin()
    if (res.code === 0 && res.data) {
      checkedIn.value = true
      streak.value = res.data.streak
      showToastMessage(`签到成功！已连续签到 ${res.data.streak} 天`)
    } else {
      showToastMessage(res.message || '签到失败')
    }
  } catch (e: any) {
    showToastMessage(e?.response?.data?.message || '请先登录')
  }
}

function handleEntryClick(action: string) {
  console.log('handleEntryClick:', action)
  if (action === 'checkin') {
    if (checkedIn.value) {
      showToastMessage('今天已经签到过了~')
      return
    }
    handleCheckin()
  } else if (action === 'guide') {
    router.push('/guide')
  } else if (action === 'help') {
    router.push('/help')
  } else if (action === 'invite') {
    if (!authStore.isLoggedIn) {
      router.push({ name: 'login', query: { redirect: '/invite' } })
      return
    }
    router.push('/invite')
  } else if (action === 'support') {
    router.push('/support')
  }
}

function showToastMessage(msg: string) {
  toastMsg.value = msg
  showToast.value = true
  if (toastTimer) clearTimeout(toastTimer)
  toastTimer = setTimeout(() => {
    showToast.value = false
  }, 2500)
}

const hotActivities = ref<HotActivity[]>([])
const leftCarouselItems = ref<HotActivity[]>([])
const rightItems = ref<HotActivity[]>([])
const carouselIndex = ref(0)
let carouselTimer: ReturnType<typeof setInterval> | null = null

const leftColumn = ref<Yangmao[]>([])
const rightColumn = ref<Yangmao[]>([])

function distributeToColumns(items: Yangmao[]) {
  leftColumn.value = []
  rightColumn.value = []
  items.forEach((item, index) => {
    if (index % 2 === 0) {
      leftColumn.value.push(item)
    } else {
      rightColumn.value.push(item)
    }
  })
}

async function loadData() {
  loading.value = true
  try {
    const res = await getYangmaoList({
      page: page.value,
      size: 20,
      category: category.value,
      keyword: keyword.value,
    })
    if (res.code === 0) {
      list.value = res.data.list
      total.value = res.data.total
      distributeToColumns(res.data.list)
    }
  } finally {
    loading.value = false
  }
}

async function loadHotActivities() {
  try {
    const res = await getHotActivities()
    if (res.code === 0) {
      const sorted = res.data || []
       rightItems.value = sorted.slice(0, 2)
       leftCarouselItems.value = sorted.slice(2)
      hotActivities.value = sorted
      startCarousel()
    }
  } catch {}
}

function startCarousel() {
  if (carouselTimer) clearInterval(carouselTimer)
  if (leftCarouselItems.value.length <= 1) return
  carouselTimer = setInterval(() => {
    carouselIndex.value = (carouselIndex.value + 1) % leftCarouselItems.value.length
  }, 3500)
}

function goToSlide(idx: number) {
  carouselIndex.value = idx
  startCarousel()
}

function onActivityClick(act: HotActivity) {
  if (!act.link_url) return
  
  if (act.link_url.startsWith('/')) {
    router.push(act.link_url)
  } else {
    let url = act.link_url
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://' + url
    }
    window.location.href = url
  }
}

function handleSearch() {
  page.value = 1
  const query: Record<string, string> = {}
  if (keyword.value.trim()) query.keyword = keyword.value.trim()
  if (category.value) query.category = category.value
  router.replace({ query })
}

function searchHot(kw: string) {
  keyword.value = kw
  handleSearch()
}

function selectCategory(cat: string) {
  category.value = cat
  page.value = 1
  const query: Record<string, string> = {}
  if (keyword.value.trim()) query.keyword = keyword.value.trim()
  if (cat) query.category = cat
  router.replace({ query })
}

function clearSearch() {
  keyword.value = ''
  page.value = 1
  const query: Record<string, string> = {}
  if (category.value) query.category = category.value
  router.replace({ query })
}

function goDetail(id: number) {
  router.push(`/detail/${id}`)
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

function difficultyLabel(d: string) {
  return { easy: '简单', medium: '中等', hard: '困难' }[d] || d
}

watch(() => route.query, (q) => {
  category.value = (q.category as string) || ''
  keyword.value = (q.keyword as string) || ''
  page.value = 1
  loadData()
})

onMounted(() => {
  loadData()
  loadHotActivities()
  checkCheckinStatus()
  loadPendingProofsCount()
})

onUnmounted(() => {
  if (carouselTimer) clearInterval(carouselTimer)
})
</script>

<template>
  <div class="home-page">
    <!-- 顶部渐变区域 -->
    <div class="top-section">
      <!-- 头部 + 搜索栏 -->
      <div class="site-header">
        <div class="header-left">
          <div class="site-title-row">
            <h1 class="site-name"><span class="logo-sheep">咩咩</span><span class="logo-rabbit">兔</span><span class="site-tagline">薅羊毛攻略平台</span></h1>
            <div class="header-icons">
              <img src="/icon/hometopa.png" alt="签到" width="22" height="22" @click="router.push('/checkin')" style="cursor:pointer" />
              <img src="/icon/hometopb.png" alt="消息" width="22" height="22" @click="router.push('/messages')" style="cursor:pointer" />
            </div>
          </div>
        </div>
      </div>
      <div class="search-bar">
          <svg class="search-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
            <circle cx="11" cy="11" r="8"/><path d="m21 21-4.35-4.35"/>
          </svg>
          <input
            v-model="keyword"
            type="text"
            placeholder="搜索优惠、薅羊毛攻略..."
            @keyup.enter="handleSearch"
          />
          <button class="search-btn" @click="handleSearch"><span class="search-divider">|</span>搜索</button>
        </div>

      <!-- 常用搜索 -->
      <div class="hot-keywords">
        <span class="hot-tag" @click="searchHot('红包')">红包</span>
        <span class="hot-tag" @click="searchHot('外卖')">外卖</span>
        <span class="hot-tag" @click="searchHot('话费充值')">话费充值</span>
        <span class="hot-tag" @click="searchHot('免费流量')">免费流量</span>
        <span class="hot-tag" @click="searchHot('立减金')">立减金</span>
      </div>

      <!-- 快捷入口 -->
      <div class="quick-entries">
        <div
          v-for="(entry, idx) in quickEntries"
          :key="idx"
          class="entry-item"
          @click="handleEntryClick(entry.action)"
        >
          <div class="entry-icon-wrap">
            <img :src="entry.icon" :alt="entry.label" class="entry-icon-img" />
            <span v-if="entry.action === 'checkin' && checkedIn" class="checkin-badge">✓</span>
            <span v-if="entry.action === 'help' && pendingProofsCount > 0" class="help-badge">{{ pendingProofsCount > 99 ? '99+' : pendingProofsCount }}</span>
          </div>
          <div class="entry-label">{{ entry.action === 'checkin' && checkedIn ? '已签到' : entry.label }}</div>
        </div>
      </div>
    </div>

    <!-- Toast 提示 -->
    <div v-if="showToast" class="toast-msg">{{ toastMsg }}</div>

    <!-- 热门活动 左1右2 -->
    <div class="hot-activities" v-if="hotActivities.length > 0">
      <div class="hot-grid">
        <!-- 左侧轮播 -->
        <div class="hot-left" v-if="leftCarouselItems.length > 0">
          <div class="hot-card hot-card-left"
            v-if="leftCarouselItems.length === 1"
            :style="{ background: leftCarouselItems[0].image_url ? `${leftCarouselItems[0].color} url(${leftCarouselItems[0].image_url}) center/cover no-repeat` : leftCarouselItems[0].color }"
            @click="onActivityClick(leftCarouselItems[0])"
          >
            <div class="hot-badge">热门</div>
            <div class="hot-title">{{ leftCarouselItems[0].title }}</div>
            <div class="hot-desc">{{ leftCarouselItems[0].description }}</div>
          </div>
          <div class="hot-carousel" v-else>
            <div class="hot-carousel-track" :style="{ transform: `translateX(-${carouselIndex * 100}%)` }">
              <div
                v-for="act in leftCarouselItems"
                :key="act.id"
                class="hot-card hot-card-left"
                :style="{ background: act.image_url ? `${act.color} url(${act.image_url}) center/cover no-repeat` : act.color }"
                @click="onActivityClick(act)"
              >
                <div class="hot-badge">热门</div>
                <div class="hot-title">{{ act.title }}</div>
                <div class="hot-desc">{{ act.description }}</div>
              </div>
            </div>
            <div class="hot-carousel-dots" v-if="leftCarouselItems.length > 1">
              <span
                v-for="(_, idx) in leftCarouselItems"
                :key="idx"
                class="hot-dot"
                :class="{ active: idx === carouselIndex }"
                @click="goToSlide(idx)"
              ></span>
            </div>
          </div>
        </div>
        <!-- 右侧2个 -->
        <div class="hot-right" v-if="rightItems.length > 0">
          <div
            v-for="act in rightItems"
            :key="act.id"
            class="hot-card hot-card-right"
            :style="{ background: act.image_url ? `${act.color} url(${act.image_url}) center/cover no-repeat` : act.color }"
            @click="onActivityClick(act)"
          >
            <div class="hot-title">{{ act.title }}</div>
            <div class="hot-desc">{{ act.description }}</div>
          </div>
        </div>
      </div>
    </div>

    <!-- 分类标签 -->
    <div class="category-tabs">
      <div
        v-for="cat in categories"
        :key="cat.key"
        class="cat-tab"
        :class="{ active: category === cat.key }"
        @click="selectCategory(cat.key)"
      >{{ cat.label }}</div>
    </div>

    <!-- 加载中 -->
    <div v-if="loading && list.length === 0" class="loading-spinner">
      <div class="spinner"></div>
    </div>

    <!-- 空状态 -->
    <div v-else-if="list.length === 0" class="empty-state">
      <svg width="64" height="64" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1" stroke-linecap="round" stroke-linejoin="round">
        <path d="M17.5 19H9a7 7 0 1 1 6.71-9h1.79a4.5 4.5 0 1 1 0 9Z"/>
      </svg>
      <p>暂无羊毛信息</p>
      <p class="empty-hint">快来发布第一条优惠信息吧~</p>
    </div>

    <!-- 瀑布流列表 -->
    <div v-else class="waterfall-container">
      <div class="waterfall-column">
        <div
          v-for="item in leftColumn"
          :key="item.id"
          class="yangmao-card card"
          @click="goDetail(item.id)"
        >
          <div class="card-cover" v-if="item.cover_image">
            <img :src="item.cover_image" :alt="item.title" />
          </div>
          <div class="card-body">
            <h3 class="card-title">{{ item.title }}</h3>
            <div class="card-earnings">{{ item.earnings }}</div>
            <div class="card-meta">
              <span class="author">{{ item.author_name || '匿名' }}</span>
              <span class="time">{{ formatTime(item.created_at) }}</span>
            </div>
            <div class="card-tags">
              <span class="tag tag-category">{{ item.category }}</span>
              <span :class="['tag', 'tag-difficulty-' + item.difficulty]">
                {{ difficultyLabel(item.difficulty) }}
              </span>
            </div>
          </div>
        </div>
      </div>

      <div class="waterfall-column">
        <div
          v-for="item in rightColumn"
          :key="item.id"
          class="yangmao-card card"
          @click="goDetail(item.id)"
        >
          <div class="card-cover" v-if="item.cover_image">
            <img :src="item.cover_image" :alt="item.title" />
          </div>
          <div class="card-body">
            <h3 class="card-title">{{ item.title }}</h3>
            <div class="card-earnings">{{ item.earnings }}</div>
            <div class="card-meta">
              <span class="author">{{ item.author_name || '匿名' }}</span>
              <span class="time">{{ formatTime(item.created_at) }}</span>
            </div>
            <div class="card-tags">
              <span class="tag tag-category">{{ item.category }}</span>
              <span :class="['tag', 'tag-difficulty-' + item.difficulty]">
                {{ difficultyLabel(item.difficulty) }}
              </span>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.home-page {
  background: #f5f5f5;
  min-height: 100vh;
}

/* ===== 顶部渐变区域 ===== */
.top-section {
  background: 
    linear-gradient(to bottom, transparent 0%, #f5f5f5 100%),
    linear-gradient(to left, #c2f8de 0%, #edf9f3 100%);
  padding-bottom: 8px;
}

/* ===== 网站头部 ===== */
.site-header {
  padding: calc(12px + env(safe-area-inset-top, 0px)) 16px 6px;
  text-align: left;
}

.header-left {
  flex: 1;
}

.site-title-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.header-icons {
  display: flex;
  gap: 6px;
  align-items: center;
}

.header-icons svg {
  cursor: pointer;
}

.site-name {
  font-size: 18px;
  font-weight: 700;
  color: #1a1a1a;
  margin: 0 0 2px;
}

.logo-sheep {
  color: #1a1a1a;
  transform: skewX(-10deg);
  display: inline-block;
  letter-spacing: 1px;
}

.logo-rabbit {
  color: #55BB8A;
  font-weight: 900;
  text-shadow: 0 1px 3px rgba(0,0,0,0.1);
}

.site-tagline {
  font-size: 12px;
  font-weight: 400;
  color: #999;
  margin-left: 6px;
}

.site-desc {
  font-size: 11px;
  color: #666;
  margin: 0 0 10px;
}

.search-bar {
  display: flex;
  align-items: center;
  background: #fff;
  border-radius: 8px;
  padding: 6px 8px 6px 12px;
  gap: 8px;
  border: none;
  box-shadow: 0 1px 4px rgba(0,0,0,0.06);
  margin: 0 5%;
}

.search-icon {
  flex-shrink: 0;
  color: #1a1a1a;
}

.search-bar input {
  flex: 1;
  border: none;
  outline: none;
  font-size: 13px;
  background: transparent;
  min-width: 0;
  color: #333;
}

.search-bar input::placeholder {
  color: #999;
}

.search-btn {
  background: none;
  color: #1a1a1a;
  border: none;
  padding: 4px 8px;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
  transition: color 0.2s;
  font-size: 13px;
  font-weight: 500;
  gap: 8px;
}

.search-btn:hover {
  color: #1a1a1a;
}

.search-divider {
  color: #ccc;
  font-weight: 300;
}

/* ===== 常用搜索 ===== */
.hot-keywords {
  display: flex;
  gap: 12px;
  padding: 8px 16px 0;
}

.hot-tag {
  color: #999;
  font-size: 11px;
  cursor: pointer;
  transition: color 0.2s;
}

.hot-tag:hover {
  color: #333;
}

/* ===== 分类标签 ===== */
.category-tabs {
  display: flex;
  gap: 0;
  padding: 0 4px;
  overflow-x: auto;
  -webkit-overflow-scrolling: touch;
  scrollbar-width: none;
  border-bottom: 1px solid #f0f0f0;
}

.category-tabs::-webkit-scrollbar {
  display: none;
}

.cat-tab {
  padding: 12px 6px;
  font-size: 14px;
  color: #666;
  cursor: pointer;
  white-space: nowrap;
  position: relative;
  transition: color 0.2s;
  flex-shrink: 0;
}

.cat-tab:hover {
  color: #111;
}

.cat-tab.active {
  color: #111;
  font-weight: 600;
}

/* ===== 快捷入口 ===== */
.quick-entries {
  display: flex;
  justify-content: space-between;
  gap: 12px;
  padding: 8px 5% 4px;
  background: transparent;
  margin-bottom: 0;
  overflow-x: auto;
  -webkit-overflow-scrolling: touch;
  scrollbar-width: none;
}

.quick-entries::-webkit-scrollbar {
  display: none;
}

.entry-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 0;
  cursor: pointer;
  padding: 4px 12px;
  border-radius: 12px;
  background: #fff;
  overflow: hidden;
  flex-shrink: 0;
  min-width: 64px;
}

.entry-icon-wrap {
  width: 50px;
  height: 50px;
  display: flex;
  align-items: center;
  justify-content: center;
  position: relative;
}

.entry-icon-img {
  width: 32px;
  height: 32px;
  object-fit: contain;
}

.entry-item:active .entry-icon-img {
  transform: scale(0.92);
}

.entry-item:active {
  background: #eeeeee;
}

.entry-label {
  font-size: 10px;
  color: #333;
  font-weight: 500;
  margin-top: 0;
}

.checkin-badge {
  position: absolute;
  top: -2px;
  right: -2px;
  width: 16px;
  height: 16px;
  background: #1a1a1a;
  color: #fff;
  font-size: 10px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-weight: 700;
}

.help-badge {
  position: absolute;
  top: -4px;
  right: -4px;
  min-width: 16px;
  height: 16px;
  padding: 0 4px;
  background: #ef4444;
  color: #fff;
  font-size: 10px;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-weight: 700;
  box-sizing: border-box;
}

.toast-msg {
  position: fixed;
  top: 70px;
  left: 50%;
  transform: translateX(-50%);
  background: rgba(0,0,0,0.75);
  color: #fff;
  padding: 8px 20px;
  border-radius: 20px;
  font-size: 14px;
  z-index: 9999;
  animation: toastIn 0.2s ease;
}

@keyframes toastIn {
  from { opacity: 0; transform: translateX(-50%) translateY(-8px); }
  to { opacity: 1; transform: translateX(-50%) translateY(0); }
}

/* ===== 热门活动 左1右2 ===== */
.hot-activities {
  background: transparent;
  padding: 0 16px 8px;
  margin-top: 0;
}

.hot-grid {
  display: flex;
  gap: 8px;
  height: 170px;
}

.hot-left {
  flex: 3;
  min-width: 0;
  position: relative;
}

.hot-carousel {
  width: 100%;
  height: 100%;
  overflow: hidden;
  border-radius: 12px;
  position: relative;
}

.hot-carousel-track {
  display: flex;
  height: 100%;
  transition: transform 0.5s ease;
}

.hot-carousel-dots {
  position: absolute;
  bottom: 8px;
  left: 50%;
  transform: translateX(-50%);
  display: flex;
  gap: 4px;
  z-index: 3;
}

.hot-dot {
  width: 5px;
  height: 5px;
  border-radius: 50%;
  background: rgba(255,255,255,0.5);
  cursor: pointer;
  transition: all 0.3s;
}

.hot-dot.active {
  width: 14px;
  border-radius: 3px;
  background: #fff;
}

.hot-right {
  flex: 4;
  display: flex;
  flex-direction: column;
  gap: 8px;
  min-width: 0;
}

.hot-card {
  border-radius: 12px;
  padding: 12px;
  cursor: pointer;
  color: #fff;
  display: flex;
  flex-direction: column;
  justify-content: flex-end;
  transition: transform 0.2s;
  background-size: cover;
  background-position: center;
  position: relative;
  overflow: hidden;
}

.hot-card::before {
  content: '';
  position: absolute;
  inset: 0;
  background: linear-gradient(to top, rgba(0,0,0,0.4), transparent);
  z-index: 1;
}

.hot-card > * {
  position: relative;
  z-index: 2;
}

.hot-card:active {
  transform: scale(0.97);
}

.hot-card-left {
  width: 100%;
  height: 100%;
  flex-shrink: 0;
}

.hot-card-right {
  flex: 1;
}

.hot-badge {
  display: inline-block;
  width: fit-content;
  padding: 2px 8px;
  border-radius: 12px;
  background: rgba(255,255,255,0.25);
  color: #fff;
  font-size: 10px;
  font-weight: 600;
  margin-bottom: 6px;
}

.hot-title {
  font-size: 13px;
  font-weight: 700;
  line-height: 1.3;
  margin-bottom: 2px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.hot-desc {
  font-size: 10px;
  opacity: 0.85;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

/* ===== 瀑布流 ===== */
.waterfall-container {
  display: flex;
  gap: 8px;
  padding: 8px;
  padding-bottom: 80px !important;
}

.waterfall-column {
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 8px;
}

/* ===== 卡片 ===== */
.yangmao-card {
  border-radius: 12px;
  overflow: hidden;
  background: #fff;
  transition: transform 0.2s, box-shadow 0.2s;
}

.yangmao-card:active {
  transform: scale(0.98);
}

.card-cover {
  width: 100%;
  aspect-ratio: 4/3;
  overflow: hidden;
  background: #f5f5f5;
}

.card-cover img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.card-cover-placeholder {
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, #fff5f0 0%, #ffe8dc 100%);
}

.placeholder-icon {
  font-size: 36px;
}

.card-body {
  padding: 10px 12px;
}

.card-title {
  font-size: 14px;
  font-weight: 500;
  color: #333;
  margin-bottom: 6px;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
  line-height: 1.4;
}

.card-earnings {
  font-size: 15px;
  font-weight: 600;
  color: #1a1a1a;
  margin-bottom: 6px;
}

.card-meta {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 11px;
  color: #999;
  margin-bottom: 6px;
}

.author {
  max-width: 70px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.card-tags {
  display: flex;
  gap: 4px;
  flex-wrap: wrap;
}

.tag {
  display: inline-block;
  padding: 2px 8px;
  border-radius: 10px;
  font-size: 11px;
  font-weight: 500;
}

.tag-category {
  background: rgba(26, 26, 26, 0.06);
  color: #1a1a1a;
}

.tag-difficulty-easy {
  background: rgba(34, 197, 94, 0.1);
  color: #16a34a;
}

.tag-difficulty-medium {
  background: rgba(234, 179, 8, 0.1);
  color: #ca8a04;
}

.tag-difficulty-hard {
  background: rgba(239, 68, 68, 0.1);
  color: #dc2626;
}

/* ===== 加载/空状态 ===== */
.loading-spinner {
  display: flex;
  justify-content: center;
  padding: 60px 0;
}

.spinner {
  width: 28px;
  height: 28px;
  border: 3px solid #eee;
  border-top-color: #1a1a1a;
  border-radius: 50%;
  animation: spin 0.6s linear infinite;
}

@keyframes spin {
  to { transform: rotate(360deg); }
}

.empty-state {
  text-align: center;
  padding: 60px 20px;
  color: #ccc;
}

.empty-state p {
  margin-top: 12px;
  font-size: 14px;
  color: #999;
}

.empty-hint {
  font-size: 12px !important;
  color: #ccc !important;
  margin-top: 4px !important;
}

/* ===== PC 端适配 ===== */
@media (min-width: 768px) {
  .home-page {
    background: transparent;
  }

  .site-header,
  .search-bar,
  .hot-keywords,
  .category-tabs {
    display: none;
  }

  .top-section {
    background: transparent;
    padding-bottom: 0;
  }

  .quick-entries {
    display: grid;
    grid-template-columns: repeat(5, 1fr);
    gap: 16px;
    padding: 0 5% 20px;
    background: transparent;
    margin-bottom: 0;
  }

  .entry-item {
    flex-direction: row;
    gap: 12px;
    padding: 16px 20px;
    min-width: 0;
    border-radius: 12px;
    background: #fff;
    box-shadow: 0 1px 4px rgba(0,0,0,0.04);
    transition: all 0.2s;
  }

  .entry-item:hover {
    transform: translateY(-2px);
    box-shadow: 0 4px 12px rgba(0,0,0,0.08);
    background: #fff;
  }

  .entry-item:active {
    transform: scale(1);
    background: #fff;
  }

  .entry-icon-wrap {
    width: 44px;
    height: 44px;
  }

  .entry-icon-img {
    width: 32px;
    height: 32px;
  }

  .entry-label {
    font-size: 13px;
  }

  .checkin-badge {
    top: -4px;
    right: -4px;
    width: 18px;
    height: 18px;
    font-size: 11px;
  }

  .toast-msg {
    top: 72px;
  }

  .hot-activities {
    padding: 0 0 24px;
  }

  .hot-grid {
    height: 200px;
    gap: 12px;
  }

  .hot-card {
    padding: 16px;
    border-radius: 14px;
  }

  .hot-title {
    font-size: 15px;
  }

  .hot-desc {
    font-size: 12px;
  }

  .hot-dot {
    width: 6px;
    height: 6px;
  }

  .hot-dot.active {
    width: 16px;
  }

  .waterfall-container {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 16px;
    padding: 0;
  }

  .waterfall-column {
    display: contents;
  }

  .yangmao-card {
    transition: transform 0.2s, box-shadow 0.2s;
  }

  .yangmao-card:hover {
    transform: translateY(-4px);
    box-shadow: 0 8px 24px rgba(0,0,0,0.1);
    cursor: pointer;
  }

  .yangmao-card:active {
    transform: translateY(-2px);
  }

  .card-cover {
    aspect-ratio: 16/10;
  }

  .card-body {
    padding: 14px 16px;
  }

  .card-title {
    font-size: 15px;
    margin-bottom: 8px;
  }

  .card-earnings {
    font-size: 17px;
  }

  .card-meta {
    font-size: 12px;
  }

  .placeholder-icon {
    font-size: 48px;
  }
}

/* ===== 移动端适配 ===== */
@media (max-width: 767px) {
  .search-header {
    padding: 10px 12px;
  }

  .cat-tab {
    padding: 10px 6px;
  }

  .quick-entries {
    justify-content: space-between;
    gap: 10px;
    padding: 6px 5% 4px;
  }

  .entry-item {
    min-width: 60px;
    padding: 4px 10px;
  }

  .entry-icon-wrap {
    width: 50px;
    height: 50px;
  }

  .entry-icon-svg {
    width: 44px;
    height: 44px;
  }

  .entry-label {
    font-size: 10px;
  }

  .waterfall-container {
    padding: 6px;
    gap: 6px;
  }

  .hot-grid {
    height: 150px;
  }

  .hot-card {
    padding: 10px;
    border-radius: 10px;
  }

  .hot-title {
    font-size: 12px;
  }

  .hot-desc {
    font-size: 9px;
  }

  .yangmao-card {
    border-radius: 10px;
  }

  .card-body {
    padding: 8px 10px;
  }

  .card-title {
    font-size: 13px;
  }

  .card-earnings {
    font-size: 14px;
  }
}
</style>
