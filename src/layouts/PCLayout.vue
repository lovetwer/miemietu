<script setup lang="ts">
import { ref, computed } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useAuthStore } from '@/stores/auth'

const router = useRouter()
const route = useRoute()
const authStore = useAuthStore()
const searchKeyword = ref('')

const isLoggedIn = computed(() => authStore.isLoggedIn)
const user = computed(() => authStore.user)

const categories = [
  { key: '', label: '推荐' },
  { key: '金融薅毛', label: '金融薅毛' },
  { key: '电商优惠', label: '电商优惠' },
  { key: '话费流量', label: '话费流量' },
  { key: '会员权益', label: '会员权益' },
  { key: '其他', label: '其他' },
]

const mainNav = [
  { path: '/', label: '首页', svg: '<circle cx="12" cy="12" r="10"/><path d="M12 6v6l4 2"/>' },
  { path: '/pdd-team', label: '百亿补贴组队', svg: '<path d="M12 2L2 7l10 5 10-5-10-5zM2 17l10 5 10-5M2 12l10 5 10-5"/>' },
  { path: '/messages', label: '消息中心', svg: '<path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"/><path d="M13.73 21a2 2 0 0 1-3.46 0"/>' },
  { path: '/profile', label: '个人中心', svg: '<path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/>' },
]

const toolNav = [
  { path: '/publish', label: '发布羊毛', svg: '<circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="16"/><line x1="8" y1="12" x2="16" y2="12"/>' },
  { path: '/checkin', label: '每日签到', svg: '<rect x="3" y="4" width="18" height="18" rx="2" ry="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/>' },
  { path: '/invite', label: '新人邀请', svg: '<path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="8.5" cy="7" r="4"/><line x1="20" y1="8" x2="20" y2="14"/><line x1="23" y1="11" x2="17" y2="11"/>' },
  { path: '/redeem', label: '积分兑换', svg: '<circle cx="12" cy="12" r="10"/><path d="M8 14s1.5 2 4 2 4-2 4-2"/><line x1="9" y1="9" x2="9.01" y2="9"/><line x1="15" y1="9" x2="15.01" y2="9"/>' },
]

const helpNav = [
  { path: '/guide', label: '薅毛攻略', svg: '<path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"/><path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"/>' },
  { path: '/support', label: '客服帮助', svg: '<circle cx="12" cy="12" r="10"/><path d="M9.09 9a3 3 0 0 1 5.83 1c0 2-3 3-3 3"/><line x1="12" y1="17" x2="12.01" y2="17"/>' },
  { path: '/help', label: '平台互助', svg: '<path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/>' },
]

const activeNav = computed(() => route.path)
const isAdminRoute = computed(() => route.path.startsWith('/admin'))

function handleSearch() {
  if (searchKeyword.value.trim()) {
    router.push({ path: '/', query: { keyword: searchKeyword.value.trim() } })
  }
}

function handleLogout() {
  authStore.logout()
  router.push('/')
}

function navigateCategory(cat: string) {
  router.push({ path: '/', query: cat === '' ? {} : { category: cat } })
}

function handleNavClick(item: { path: string; label?: string }) {
  if (item.path === '/profile' && !isLoggedIn.value) {
    router.push('/login')
    return
  }
  router.push(item.path)
}

const currentCategory = computed(() => (route.query.category as string) || '')
</script>

<template>
  <div class="pc-layout">
    <aside v-if="!isAdminRoute" class="pc-sidebar">
      <router-link to="/" class="sidebar-logo">
        <div class="logo-icon">
          <svg width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
            <path d="M17.5 19H9a7 7 0 1 1 6.71-9h1.79a4.5 4.5 0 1 1 0 9Z"/>
          </svg>
        </div>
        <span class="logo-text">咩咩兔</span>
      </router-link>

      <nav class="sidebar-nav">
        <div class="nav-section">
          <div class="nav-section-label">主导航</div>
          <a
            v-for="item in mainNav"
            :key="item.path"
            class="nav-item"
            :class="{ active: activeNav === item.path }"
            @click="handleNavClick(item)"
          >
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" v-html="item.svg"></svg>
            <span>{{ item.label }}</span>
          </a>
        </div>

        <div class="nav-section">
          <div class="nav-section-label">快捷工具</div>
          <a
            v-for="item in toolNav"
            :key="item.path"
            class="nav-item"
            :class="{ active: activeNav === item.path }"
            @click="handleNavClick(item)"
          >
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" v-html="item.svg"></svg>
            <span>{{ item.label }}</span>
          </a>
        </div>

        <div class="nav-section">
          <div class="nav-section-label">帮助</div>
          <a
            v-for="item in helpNav"
            :key="item.path"
            class="nav-item"
            :class="{ active: activeNav === item.path }"
            @click="handleNavClick(item)"
          >
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" v-html="item.svg"></svg>
            <span>{{ item.label }}</span>
          </a>
        </div>
      </nav>

      <div class="sidebar-footer">
        <div v-if="isLoggedIn" class="sidebar-user">
          <div class="sidebar-avatar">{{ user?.username?.charAt(0) || '?' }}</div>
          <div class="sidebar-user-info">
            <div class="sidebar-username">{{ user?.username }}</div>
            <div class="sidebar-points">{{ user?.points || 0 }} 积分</div>
          </div>
          <div class="sidebar-dropdown">
            <div class="sidebar-dropdown-menu">
              <router-link to="/setting" class="dropdown-item">账号设置</router-link>
              <a class="dropdown-item" @click="handleLogout">退出登录</a>
            </div>
          </div>
        </div>
        <div v-else class="sidebar-login">
          <router-link to="/login" class="sidebar-login-btn">登录 / 注册</router-link>
        </div>
      </div>
    </aside>

    <div class="pc-main-area" :class="{ 'no-sidebar': isAdminRoute }">
      <header class="pc-topbar">
        <div class="topbar-search">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
            <circle cx="11" cy="11" r="8"/><path d="m21 21-4.35-4.35"/>
          </svg>
          <input
            v-model="searchKeyword"
            type="text"
            placeholder="搜索优惠、薅羊毛攻略..."
            @keyup.enter="handleSearch"
          />
          <button v-if="searchKeyword" class="search-clear" @click="searchKeyword = ''">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
          </button>
        </div>

        <div class="topbar-actions">
          <template v-if="isLoggedIn">
            <router-link to="/publish" class="topbar-publish-btn">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                <circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="16"/><line x1="8" y1="12" x2="16" y2="12"/>
              </svg>
              发布
            </router-link>
            <div class="topbar-user">
              <div class="topbar-avatar">{{ user?.username?.charAt(0) }}</div>
              <span class="topbar-username">{{ user?.username }}</span>
              <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="6 9 12 15 18 9"/></svg>
              <div class="topbar-dropdown">
                <div class="topbar-dropdown-menu">
                  <router-link to="/profile" class="dropdown-item">个人中心</router-link>
                  <router-link to="/setting" class="dropdown-item">账号设置</router-link>
                  <router-link v-if="authStore.isAdmin" to="/admin" class="dropdown-item">后台管理</router-link>
                  <div class="dropdown-divider"></div>
                  <a class="dropdown-item danger" @click="handleLogout">退出登录</a>
                </div>
              </div>
            </div>
          </template>
          <template v-else>
            <router-link to="/login" class="topbar-login-btn">登录</router-link>
            <router-link to="/register" class="topbar-register-btn">注册</router-link>
          </template>
        </div>
      </header>

      <div v-if="route.path === '/' && !isAdminRoute" class="pc-category-bar">
        <span
          v-for="cat in categories"
          :key="cat.key"
          class="cat-item"
          :class="{ active: currentCategory === cat.key }"
          @click="navigateCategory(cat.key)"
        >{{ cat.label }}</span>
      </div>

      <main class="pc-content">
        <router-view />
      </main>
    </div>
  </div>
</template>

<style scoped>
.pc-layout {
  display: flex;
  min-height: 100vh;
  background: #f5f6f8;
}

.pc-sidebar {
  width: 240px;
  min-height: 100vh;
  background: #fff;
  border-right: 1px solid #eee;
  display: flex;
  flex-direction: column;
  position: fixed;
  top: 0;
  left: 0;
  bottom: 0;
  z-index: 50;
  overflow-y: auto;
}

.sidebar-logo {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 18px 20px;
  text-decoration: none;
  color: #1a1a1a;
  border-bottom: 1px solid #f0f0f0;
}

.logo-icon {
  width: 38px;
  height: 38px;
  border-radius: 10px;
  background: linear-gradient(135deg, #55BB8A, #3da06b);
  color: #fff;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.logo-text {
  font-size: 20px;
  font-weight: 800;
  letter-spacing: 1px;
}

.sidebar-nav {
  flex: 1;
  padding: 12px 10px;
  overflow-y: auto;
}

.nav-section {
  margin-bottom: 16px;
}

.nav-section-label {
  font-size: 11px;
  font-weight: 600;
  color: #bbb;
  text-transform: uppercase;
  letter-spacing: 0.5px;
  padding: 0 12px;
  margin-bottom: 6px;
}

.nav-item {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 9px 12px;
  border-radius: 8px;
  font-size: 14px;
  color: #555;
  cursor: pointer;
  text-decoration: none;
  transition: all 0.15s;
  margin-bottom: 2px;
}

.nav-item:hover {
  background: #f5f5f5;
  color: #1a1a1a;
}

.nav-item.active {
  background: #f0faf4;
  color: #3da06b;
  font-weight: 600;
}

.nav-item.active svg {
  stroke: #3da06b;
}

.nav-item svg {
  flex-shrink: 0;
  color: #999;
}

.nav-item:hover svg {
  color: #555;
}

.sidebar-footer {
  padding: 12px 14px;
  border-top: 1px solid #f0f0f0;
}

.sidebar-user {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 6px;
  border-radius: 10px;
  cursor: pointer;
  position: relative;
  transition: background 0.15s;
}

.sidebar-user:hover {
  background: #f5f5f5;
}

.sidebar-avatar {
  width: 36px;
  height: 36px;
  border-radius: 50%;
  background: linear-gradient(135deg, #55BB8A, #3da06b);
  color: #fff;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 15px;
  font-weight: 700;
  flex-shrink: 0;
}

.sidebar-user-info {
  flex: 1;
  min-width: 0;
}

.sidebar-username {
  font-size: 13px;
  font-weight: 600;
  color: #1a1a1a;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.sidebar-points {
  font-size: 11px;
  color: #3da06b;
}

.sidebar-dropdown {
  position: absolute;
  left: 0;
  right: 0;
  bottom: 100%;
  display: none;
  padding-bottom: 6px;
}

.sidebar-user:hover .sidebar-dropdown {
  display: block;
}

.sidebar-dropdown-menu {
  background: #fff;
  border-radius: 10px;
  box-shadow: 0 4px 20px rgba(0,0,0,0.1);
  padding: 6px;
  border: 1px solid #eee;
}

.sidebar-dropdown-menu .dropdown-item {
  display: block;
  padding: 8px 14px;
  font-size: 13px;
  color: #333;
  text-decoration: none;
  border-radius: 6px;
  transition: background 0.15s;
  cursor: pointer;
}

.sidebar-dropdown-menu .dropdown-item:hover {
  background: #f5f5f5;
}

.sidebar-login {
  text-align: center;
}

.sidebar-login-btn {
  display: block;
  padding: 8px;
  background: #f5f5f5;
  color: #555;
  border-radius: 8px;
  font-size: 13px;
  font-weight: 500;
  text-decoration: none;
  transition: all 0.15s;
}

.sidebar-login-btn:hover {
  background: #e8e8e8;
  color: #1a1a1a;
}

.pc-main-area {
  flex: 1;
  margin-left: 240px;
  display: flex;
  flex-direction: column;
  min-height: 100vh;
}

.pc-main-area.no-sidebar {
  margin-left: 0;
}

.pc-topbar {
  display: flex;
  align-items: center;
  gap: 16px;
  padding: 0 24px;
  height: 56px;
  background: #fff;
  border-bottom: 1px solid #eee;
  position: sticky;
  top: 0;
  z-index: 40;
}

.topbar-search {
  flex: 1;
  max-width: 520px;
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 7px 14px;
  background: #f5f5f5;
  border-radius: 10px;
  border: 1.5px solid transparent;
  transition: all 0.2s;
}

.topbar-search:focus-within {
  border-color: #3da06b;
  background: #fff;
  box-shadow: 0 0 0 3px rgba(61, 160, 107, 0.08);
}

.topbar-search svg {
  color: #aaa;
  flex-shrink: 0;
}

.topbar-search input {
  flex: 1;
  border: none;
  background: transparent;
  outline: none;
  font-size: 14px;
  color: #333;
}

.topbar-search input::placeholder {
  color: #bbb;
}

.search-clear {
  background: none;
  border: none;
  cursor: pointer;
  color: #999;
  padding: 2px;
  display: flex;
}

.topbar-actions {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-left: auto;
}

.topbar-publish-btn {
  display: flex;
  align-items: center;
  gap: 4px;
  padding: 6px 14px;
  background: linear-gradient(135deg, #55BB8A, #3da06b);
  color: #fff;
  border-radius: 8px;
  font-size: 13px;
  font-weight: 600;
  text-decoration: none;
  transition: all 0.2s;
}

.topbar-publish-btn:hover {
  opacity: 0.9;
  transform: translateY(-1px);
  box-shadow: 0 2px 8px rgba(61, 160, 107, 0.3);
}

.topbar-login-btn {
  padding: 6px 16px;
  border: 1.5px solid #ddd;
  color: #555;
  border-radius: 8px;
  font-size: 13px;
  text-decoration: none;
  transition: all 0.15s;
}

.topbar-login-btn:hover {
  border-color: #aaa;
  color: #333;
}

.topbar-register-btn {
  padding: 6px 16px;
  background: #3da06b;
  color: #fff;
  border-radius: 8px;
  font-size: 13px;
  font-weight: 600;
  text-decoration: none;
  transition: all 0.15s;
}

.topbar-register-btn:hover {
  background: #55BB8A;
}

.topbar-user {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 4px 10px 4px 6px;
  border-radius: 10px;
  cursor: pointer;
  position: relative;
  transition: background 0.15s;
}

.topbar-user:hover {
  background: #f5f5f5;
}

.topbar-avatar {
  width: 30px;
  height: 30px;
  border-radius: 50%;
  background: linear-gradient(135deg, #55BB8A, #3da06b);
  color: #fff;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 13px;
  font-weight: 700;
  flex-shrink: 0;
}

.topbar-username {
  font-size: 13px;
  color: #333;
  font-weight: 500;
  max-width: 80px;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.topbar-user:hover .topbar-dropdown {
  display: block;
}

.topbar-dropdown {
  display: none;
  position: absolute;
  top: 100%;
  right: 0;
  padding-top: 6px;
  z-index: 100;
  min-width: 140px;
}

.topbar-dropdown-menu {
  background: #fff;
  border-radius: 10px;
  box-shadow: 0 4px 20px rgba(0,0,0,0.12);
  padding: 6px;
  border: 1px solid #eee;
}

.topbar-dropdown-menu .dropdown-item {
  display: block;
  padding: 8px 14px;
  font-size: 13px;
  color: #333;
  text-decoration: none;
  border-radius: 6px;
  transition: background 0.15s;
  cursor: pointer;
}

.topbar-dropdown-menu .dropdown-item:hover {
  background: #f5f5f5;
}

.topbar-dropdown-menu .dropdown-item.danger {
  color: #e53935;
}

.topbar-dropdown-menu .dropdown-item.danger:hover {
  background: #fef2f2;
}

.dropdown-divider {
  height: 1px;
  background: #eee;
  margin: 4px 0;
}

.pc-category-bar {
  display: flex;
  gap: 6px;
  padding: 12px 24px;
  background: #fff;
  border-bottom: 1px solid #f0f0f0;
  overflow-x: auto;
}

.cat-item {
  padding: 6px 16px;
  border-radius: 20px;
  font-size: 13px;
  color: #666;
  cursor: pointer;
  white-space: nowrap;
  transition: all 0.15s;
  font-weight: 500;
}

.cat-item:hover {
  color: #333;
  background: #f5f5f5;
}

.cat-item.active {
  color: #fff;
  background: linear-gradient(135deg, #55BB8A, #3da06b);
  font-weight: 600;
}

.pc-content {
  flex: 1;
  padding: 20px 24px;
}
</style>