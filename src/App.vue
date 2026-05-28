<script setup lang="ts">
import { onMounted } from 'vue'
import { useDevice } from '@/utils/device'
import { useAuthStore } from '@/stores/auth'
import PCLayout from '@/layouts/PCLayout.vue'
import MobileLayout from '@/layouts/MobileLayout.vue'

const { isMobile } = useDevice()
const authStore = useAuthStore()

onMounted(() => {
  if (authStore.token) {
    authStore.fetchMe()
  }
})
</script>

<template>
  <MobileLayout v-if="isMobile" />
  <PCLayout v-else />
</template>
