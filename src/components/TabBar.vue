<script setup lang="ts">
import { computed, onMounted, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import { useMessageStore } from '@/stores/message'

const route = useRoute()
const router = useRouter()
const authStore = useAuthStore()
const messageStore = useMessageStore()

const currentPath = computed(() => route.path)
const unreadCount = computed(() => messageStore.unreadCount)

const tabs = [
  { path: '/', label: '首页', icon: 'discount' },
  { path: '/pdd-team', label: '优惠', icon: 'money' },
  { path: '/publish', label: '发布', icon: 'post' },
  { path: '/messages', label: '消息', icon: 'message' },
  { path: '/profile', label: '我的', icon: 'profile' },
]

function navigate(path: string) {
  router.push(path)
}

watch(() => route.path, () => {
  if (authStore.isLoggedIn) {
    messageStore.loadUnreadCount()
  }
})

onMounted(() => {
  if (authStore.isLoggedIn) {
    messageStore.loadUnreadCount()
  }
})
</script>

<template>
  <div class="tab-bar">
    <div
      v-for="tab in tabs"
      :key="tab.path"
      class="tab-item"
      :class="{ active: currentPath === tab.path, 'is-post': tab.icon === 'post' }"
      @click="navigate(tab.path)"
      
    >
    
      <!-- 首页图标（显示器+剪刀） -->
      <svg v-if="tab.icon === 'discount'" width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg"
        stroke-linecap="round" stroke-linejoin="round">
        <path :stroke="currentPath === tab.path ? '#1f1f1f' : '#666'" :stroke-width="currentPath === tab.path ? '1.5' : '1'" d="M3 8a3 3 0 0 1 3-3h12a3 3 0 0 1 3 3v8a3 3 0 0 1-3 3H6a3 3 0 0 1-3-3z"></path>
        <path :stroke="currentPath === tab.path ? '#55BB8A' : '#666'" :stroke-width="currentPath === tab.path ? '1.5' : '1'" d="m7 16l3-3l3 3m-5-3c-.789 0-2-.672-2-1.5S6.711 10 7.5 10c1.128-.02 2.077 1.17 2.5 3c.423-1.83 1.372-3.02 2.5-3c.789 0 1.5.672 1.5 1.5S12.789 13 12 13z"></path>
      </svg>

      <!-- 优惠图标 -->
      <svg v-if="tab.icon === 'money'" width="24" height="24" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
        <path fill="none" :stroke="currentPath === tab.path ? '#1f1f1f' : '#666'" :stroke-width="currentPath === tab.path ? '1.5' : '1'" stroke-linejoin="round"
          d="m10.532 5.1l2.786 3.26l-.301.336C7.283 9.982 3 15.103 3 21.225c0 5.382 4.368 9.75 9.75 9.75h6.17c5.382 0 9.75-4.367 9.75-9.749c.01-6.123-4.273-11.244-10.007-12.53a1.104 1.104 0 0 0-.11-.615l2.37-2.713l.153-.236a1.956 1.956 0 0 0-2.892-2.423l-.843-1a2.02 2.02 0 0 0-3.008-.005l-.883.986a1.96 1.96 0 0 0-2.918 2.41Z"/>
        <path :fill="currentPath === tab.path ? '#55BB8A' : '#666'"
          d="M15.84 19.345h.07c1.5.04 2.7 1.26 2.7 2.76c0 1.28-.87 2.35-2.05 2.67v1.12c0 .4-.32.72-.72.72c-.4 0-.72-.32-.72-.72v-1.12a2.769 2.769 0 0 1-2.05-2.67c0-.4.32-.72.72-.72c.4 0 .72.32.72.72c0 .74.59 1.33 1.32 1.33c.73 0 1.33-.6 1.33-1.33c0-.73-.6-1.33-1.33-1.33h-.07a2.765 2.765 0 0 1-2.69-2.76c0-1.28.87-2.35 2.05-2.67v-1.12c0-.4.32-.72.72-.72c.4 0 .72.32.72.72v1.12c1.18.32 2.05 1.39 2.05 2.67c0 .4-.32.72-.72.72c-.4 0-.72-.32-.72-.72c0-.73-.6-1.33-1.33-1.33c-.73 0-1.33.6-1.33 1.33c0 .73.6 1.33 1.33 1.33"/>
      </svg>


      <!-- 发布图标 -->
      <svg v-if="tab.icon === 'post'" width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" stroke-width="1.5">
        <circle cx="12" cy="12" r="10" fill="#55BB8A" stroke="none"></circle>
        <path stroke="#ffffff" stroke-linecap="round" d="M15 12h-3m0 0H9m3 0V9m0 3v3"></path>
      </svg>

      <!-- 消息图标 -->
      <div class="icon-wrapper">
        <svg v-if="tab.icon === 'message'" width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg"
          stroke-linecap="round" stroke-linejoin="round" :stroke-width="currentPath === tab.path ? '1.5' : '1'">
          <path :stroke="currentPath === tab.path ? '#1f1f1f' : '#666'" d="M21.96 10.97a19.5 19.5 0 0 1 0 2.521c-.274 4.242-3.606 7.622-7.79 7.9a33 33 0 0 1-4.34 0a4.9 4.9 0 0 1-1.486-.34c-.512-.21-.768-.316-.899-.3c-.13.016-.319.155-.696.434c-.666.49-1.505.844-2.75.813c-.629-.015-.943-.023-1.084-.263s.034-.572.385-1.237c.487-.922.795-1.978.328-2.823c-.805-1.208-1.488-2.639-1.588-4.184a20 20 0 0 1 0-2.52c.274-4.242 3.606-7.622 7.79-7.9c.549-.036.608-.059 1.17-.067m.995 9.496h.01m3.986 0H16m-8 0h.009"></path>
          <path :stroke="currentPath === tab.path ? '#55BB8A' : '#666'" d="M15.015 2.387c1.073-.64 2.009-.382 2.571.028c.23.169.346.253.414.253s.183-.084.414-.253c.562-.41 1.498-.668 2.571-.028c1.408.84 1.726 3.609-1.52 5.945c-.62.445-.928.668-1.465.668s-.846-.223-1.464-.668c-3.247-2.336-2.929-5.106-1.521-5.945"></path>
        </svg>
        <span v-if="tab.icon === 'message' && unreadCount > 0" class="unread-badge">{{ unreadCount > 99 ? '99+' : unreadCount }}</span>
      </div>

      <!-- 我的图标 -->
      <svg v-if="tab.icon === 'profile'" width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg"
        :stroke-width="currentPath === tab.path ? '1.5' : '1'" stroke-linecap="round" stroke-linejoin="round">
        <path :stroke="currentPath === tab.path ? '#1f1f1f' : '#666'" d="M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2"></path>
        <circle :stroke="currentPath === tab.path ? '#55BB8A' : '#666'" :fill="currentPath === tab.path ? '#55BB8A' : 'none'" cx="12" cy="7" r="4"></circle>
      </svg>

      <span v-if="tab.icon !== 'post'" class="tab-label">{{ tab.label }}</span>
    </div>
  </div>
</template>

<style scoped>
.tab-bar {
  position: fixed;
  bottom: 0;
  left: 0;
  right: 0;
  height: 60px;
  background: #fff;
  display: flex;
  align-items: center;
  justify-content: space-around;
  box-shadow: 0 -1px 10px rgba(0, 0, 0, 0.05);
  z-index: 100;
  padding-bottom: env(safe-area-inset-bottom);
}

.tab-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 2px;
  cursor: pointer;
  padding: 6px 12px;
  border-radius: 8px;
  transition: all 0.2s;
  position: relative;
}

.tab-item:active {
  transform: scale(0.95);
}

.tab-item.is-post {
  margin-top: 0;
}

.tab-item.is-post svg {
  width: 48px;
  height: 48px;
}

.tab-label {
  font-size: 10px;
  color: #999;
  transition: color 0.2s;
}

.tab-item.active .tab-label {
  color: #1a1a1a;
  font-weight: 500;
}

.icon-wrapper {
  position: relative;
  display: flex;
  align-items: center;
  justify-content: center;
}

.unread-badge {
  position: absolute;
  top: -6px;
  right: -10px;
  min-width: 16px;
  height: 16px;
  padding: 0 4px;
  background: #ef4444;
  color: #fff;
  font-size: 10px;
  font-weight: 600;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  line-height: 1;
}
</style>
