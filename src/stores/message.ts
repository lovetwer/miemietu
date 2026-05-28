import { defineStore } from 'pinia'
import { ref } from 'vue'
import { getMessages } from '@/api/messages'

export const useMessageStore = defineStore('message', () => {
  const unreadCount = ref(0)

  async function loadUnreadCount() {
    try {
      const res = await getMessages({ page: 1, size: 1 })
      if (res.code === 0 && res.data) {
        unreadCount.value = res.data.unread
      }
    } catch {}
  }

  function setUnreadCount(count: number) {
    unreadCount.value = count
  }

  function clearUnread() {
    unreadCount.value = 0
  }

  return { unreadCount, loadUnreadCount, setUnreadCount, clearUnread }
})
