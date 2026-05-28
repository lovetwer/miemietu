<script setup lang="ts">
import { computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'

const route = useRoute()
const router = useRouter()
const authStore = useAuthStore()
const isAdmin = computed(() => authStore.isAdmin)

const menuItems = [
  { path: '/admin', label: '数据概览' },
  { path: '/admin/visitors', label: '访客统计' },
  { path: '/admin/yangmao', label: '羊毛管理' },
  { path: '/admin/guides', label: '攻略管理' },
  { path: '/admin/users', label: '用户管理' },
  { path: '/admin/hot-activities', label: '热门活动' },
  { path: '/admin/feedbacks', label: '反馈管理' },
  { path: '/admin/messages', label: '消息管理' },
  { path: '/admin/app-versions', label: '软件更新' },
]

function isActive(path: string) {
  if (path === '/admin') return route.path === '/admin'
  return route.path.startsWith(path)
}

function handleLogout() {
  authStore.logout()
  router.push('/')
}
</script>

<template>
  <div class="admin-layout">
    <aside class="sidebar">
      <div class="sidebar-brand">
        <div class="brand-icon">
          <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>
          </svg>
        </div>
        <span class="brand-text">管理后台</span>
      </div>

      <nav class="sidebar-nav">
        <router-link
          v-for="item in menuItems"
          :key="item.path"
          :to="item.path"
          class="nav-item"
          :class="{ active: isActive(item.path) }"
        >
          <span class="nav-dot"></span>
          <span class="nav-label">{{ item.label }}</span>
        </router-link>
      </nav>

      <div class="sidebar-bottom">
        <a class="nav-item" @click="router.push('/')">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="m3 9 9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/><polyline points="9 22 9 12 15 12 15 22"/></svg>
          <span class="nav-label">返回前台</span>
        </a>
        <a class="nav-item logout" @click="handleLogout">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/></svg>
          <span class="nav-label">退出登录</span>
        </a>
      </div>
    </aside>

    <main class="main-area">
      <router-view />
    </main>
  </div>
</template>

<style scoped>
.admin-layout {
  display: flex;
  min-height: 100vh;
  background: #f5f5f5;
}

.sidebar {
  width: 220px;
  background: #fff;
  border-right: 1px solid #ececec;
  display: flex;
  flex-direction: column;
  flex-shrink: 0;
  position: fixed;
  top: 0;
  left: 0;
  bottom: 0;
  z-index: 100;
}

.sidebar-brand {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 22px 20px 18px;
  border-bottom: 1px solid #f0f0f0;
}

.brand-icon {
  width: 34px;
  height: 34px;
  border-radius: 9px;
  background: #1a1a1a;
  color: #fff;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.brand-text {
  font-size: 16px;
  font-weight: 700;
  color: #1a1a1a;
  letter-spacing: -0.3px;
}

.sidebar-nav {
  flex: 1;
  padding: 10px 12px;
  overflow-y: auto;
}

.sidebar-bottom {
  padding: 10px 12px;
  border-top: 1px solid #f0f0f0;
}

.nav-item {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 10px 14px;
  border-radius: 9px;
  font-size: 14px;
  color: #555;
  text-decoration: none;
  cursor: pointer;
  transition: all 0.18s;
  margin-bottom: 2px;
  font-weight: 500;
}

.nav-item:hover {
  background: #f5f5f5;
  color: #1a1a1a;
}

.nav-item.active {
  background: #f0f0f0;
  color: #1a1a1a;
  font-weight: 600;
}

.nav-dot {
  width: 6px;
  height: 6px;
  border-radius: 50%;
  background: transparent;
  flex-shrink: 0;
  transition: background 0.18s;
}

.nav-item.active .nav-dot {
  background: #1a1a1a;
}

.nav-item.logout {
  color: #c62828;
}

.nav-item.logout:hover {
  background: #fef2f2;
}

.main-area {
  flex: 1;
  margin-left: 220px;
  padding: 28px 28px 40px;
  min-width: 0;
}

@media (max-width: 767px) {
  .sidebar {
    width: 100%;
    position: static;
    flex-direction: column;
    height: auto;
    border-right: none;
    border-bottom: 1px solid #ececec;
  }

  .sidebar-brand {
    padding: 14px 16px;
  }

  .sidebar-nav {
    display: flex;
    padding: 6px 8px;
    gap: 2px;
    overflow-x: auto;
  }

  .sidebar-bottom {
    display: flex;
    padding: 4px 8px;
    border-top: 1px solid #f0f0f0;
  }

  .nav-item {
    padding: 8px 12px;
    margin: 0;
    border-radius: 8px;
    font-size: 13px;
    white-space: nowrap;
  }

  .nav-item .nav-dot {
    display: none;
  }

  .main-area {
    margin-left: 0;
    padding: 16px;
  }
}
</style>