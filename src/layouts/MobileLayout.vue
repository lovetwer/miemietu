<script setup lang="ts">
import { computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import TabBar from '@/components/TabBar.vue'
import CustomTopBar from '@/components/CustomTopBar.vue'

const route = useRoute()
const router = useRouter()
const authStore = useAuthStore()

const isLoggedIn = computed(() => authStore.isLoggedIn)

const tabPages = ['/', '/pdd-team', '/messages', '/profile']

const hideTabBar = computed(() => !tabPages.includes(route.path))

const showTopBar = computed(() => {
  if (tabPages.includes(route.path)) return false
  if (route.path.startsWith('/admin')) return false
  return !!route.meta.title
})

const topBarTitle = computed(() => (route.meta.title as string) || '')

function handleTab(path: string) {
  if (path === '/profile' && !isLoggedIn.value) {
    router.push('/login')
    return
  }
  router.push(path)
}
</script>

<template>
  <div class="mobile-layout">
    <CustomTopBar v-if="showTopBar" :title="topBarTitle" />

    <main class="mobile-main">
      <router-view />
    </main>

    <TabBar v-if="!hideTabBar" />
  </div>
</template>

<style scoped>
.mobile-layout {
  min-height: 100vh;
  display: flex;
  flex-direction: column;
  background: #f5f5f5;
  padding-top: env(safe-area-inset-top, 0px);
}

.mobile-main {
  flex: 1;
  min-height: 0;
}
</style>
