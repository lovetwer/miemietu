<script setup lang="ts">
import { useRouter } from 'vue-router'

defineProps<{
  title: string
}>()

const router = useRouter()
</script>

<template>
  <div class="custom-topbar">
    <button class="topbar-back" @click="router.back()">
      <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
        <polyline points="15 18 9 12 15 6"/>
      </svg>
    </button>
    <span class="topbar-title">{{ title }}</span>
    <div class="topbar-spacer"></div>
  </div>
</template>

<style scoped>
.custom-topbar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  height: 48px;
  padding: 0 8px;
  position: sticky;
  top: 0;
  z-index: 50;
  background: #fff;
  border-bottom: 1px solid #f0f0f0;
  padding-top: env(safe-area-inset-top, 0px);
  height: auto;
  min-height: 48px;
}

.topbar-back {
  width: 36px;
  height: 36px;
  display: flex;
  align-items: center;
  justify-content: center;
  border: none;
  background: none;
  color: #333;
  cursor: pointer;
  border-radius: 8px;
}

.topbar-back:active {
  background: #f5f5f5;
}

.topbar-title {
  font-size: 16px;
  font-weight: 700;
  color: #1a1a2e;
}

.topbar-spacer {
  width: 36px;
}
</style>