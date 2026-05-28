<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import { useMessageStore } from '@/stores/message'
import { showToast, showSuccessToast, showDialog } from 'vant'
import { getMessages, readMessage, readAllMessages, deleteMessage } from '@/api/messages'
import type { Message } from '@/api/messages'

const router = useRouter()
const authStore = useAuthStore()
const messageStore = useMessageStore()

const list = ref<Message[]>([])
const loading = ref(false)
const page = ref(1)
const total = ref(0)
const unreadCount = computed(() => messageStore.unreadCount)

const typeMap: Record<string, { label: string; color: string }> = {
  system: { label: '系统通知', color: '#3b82f6' },
  activity: { label: '活动通知', color: '#10b981' },
  warning: { label: '警告', color: '#f59e0b' },
}

async function loadMessages() {
  loading.value = true
  try {
    const res = await getMessages({ page: page.value, size: 50 })
    if (res.code === 0 && res.data) {
      list.value = res.data.list
      total.value = res.data.total
      messageStore.setUnreadCount(res.data.unread)
    }
  } finally {
    loading.value = false
  }
}

async function handleRead(item: Message) {
  if (item.is_read) return
  try {
    await readMessage(item.id)
    item.is_read = 1
    messageStore.setUnreadCount(Math.max(0, messageStore.unreadCount - 1))
  } catch {}
}

async function handleReadAll() {
  if (unreadCount.value === 0) return
  try {
    await readAllMessages()
    list.value.forEach(item => item.is_read = 1)
    messageStore.clearUnread()
    showSuccessToast('全部已读')
  } catch {
    showToast('操作失败')
  }
}

async function handleDelete(id: number) {
  const confirmed = await showDialog({
    title: '确认删除',
    message: '确定要删除这条消息吗？',
  }).catch(() => false)

  if (!confirmed) return

  try {
    await deleteMessage(id)
    list.value = list.value.filter(item => item.id !== id)
    showSuccessToast('已删除')
  } catch {
    showToast('删除失败')
  }
}

function formatDate(dateStr: string) {
  if (!dateStr) return ''
  const d = new Date(dateStr + 'Z')
  const now = new Date()
  const diff = now.getTime() - d.getTime()
  const days = Math.floor(diff / 86400000)
  if (days === 0) return '今天'
  if (days === 1) return '昨天'
  if (days < 7) return `${days}天前`
  return d.toLocaleDateString('zh-CN', { month: '2-digit', day: '2-digit' })
}

onMounted(loadMessages)
</script>

<template>
  <div class="messages-page">
    <div class="header">
      <h2>消息</h2>
      <button v-if="unreadCount > 0" class="read-all-btn" @click="handleReadAll">
        全部已读 ({{ unreadCount }})
      </button>
    </div>

    <div v-if="loading" class="loading">加载中...</div>

    <div v-else-if="list.length === 0" class="empty-state">
      <p class="empty-text">暂无消息</p>
      <p class="empty-hint">新的通知将会在这里显示</p>
    </div>

    <div v-else class="message-list">
      <div
        v-for="item in list"
        :key="item.id"
        class="message-item"
        :class="{ unread: !item.is_read }"
      >
        <div class="msg-header">
          <span :class="['type-tag', `type-${item.type}`]">
            {{ typeMap[item.type]?.label || item.type }}
          </span>
          <span class="msg-time">{{ formatDate(item.created_at) }}</span>
        </div>
        <h3 class="msg-title">{{ item.title }}</h3>
        <p class="msg-content">{{ item.content }}</p>
        <div class="msg-actions">
          <button v-if="!item.is_read" class="read-btn" @click="handleRead(item)">标记已读</button>
          <button class="delete-btn" @click.stop="handleDelete(item.id)">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <line x1="18" y1="6" x2="6" y2="18"></line>
              <line x1="6" y1="6" x2="18" y2="18"></line>
            </svg>
          </button>
        </div>
      </div>
    </div>

    <!-- vant Dialog 函数式调用需要此组件 -->
    <van-dialog />
  </div>
</template>

<style scoped>
.messages-page {
  min-height: 100vh;
  background: #f5f5f5;
}

.header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 14px 16px;
  background: #fff;
  border-bottom: 1px solid #eee;
  position: sticky;
  top: 0;
  z-index: 10;
}

.header h2 {
  font-size: 16px;
  font-weight: 600;
  color: #1a1a1a;
  margin: 0;
}

.read-all-btn {
  padding: 6px 12px;
  background: none;
  border: 1px solid #1a1a1a;
  border-radius: 6px;
  font-size: 12px;
  color: #1a1a1a;
  cursor: pointer;
}

.read-all-btn:hover {
  background: #f5f5f5;
}

.loading {
  text-align: center;
  padding: 60px 20px;
  color: #9ca3af;
}

.empty-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 80px 20px;
}

.empty-text {
  font-size: 16px;
  color: #333;
  font-weight: 500;
  margin: 0 0 4px;
}

.empty-hint {
  font-size: 13px;
  color: #999;
  margin: 0;
}

.message-list {
  padding: 12px 16px;
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.message-item {
  background: #fff;
  border-radius: 10px;
  padding: 14px;
  position: relative;
  transition: all 0.2s;
}

.message-item.unread {
  background: #fafafa;
}

.msg-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 8px;
}

.type-tag {
  font-size: 11px;
  padding: 2px 6px;
  border-radius: 4px;
  font-weight: 500;
}

.type-system {
  background: #dbeafe;
  color: #2563eb;
}

.type-activity {
  background: #d1fae5;
  color: #059669;
}

.type-warning {
  background: #fef3c7;
  color: #d97706;
}

.msg-time {
  font-size: 11px;
  color: #9ca3af;
}

.msg-title {
  font-size: 14px;
  font-weight: 600;
  color: #1a1a1a;
  margin: 0 0 6px;
}

.msg-content {
  font-size: 13px;
  color: #6b7280;
  line-height: 1.5;
  margin: 0 0 10px;
}

.msg-actions {
  display: flex;
  align-items: center;
  justify-content: flex-end;
  gap: 8px;
}

.read-btn {
  padding: 4px 10px;
  background: none;
  border: 1px solid #1a1a1a;
  border-radius: 4px;
  font-size: 11px;
  color: #1a1a1a;
  cursor: pointer;
}

.read-btn:hover {
  background: #f5f5f5;
}

.delete-btn {
  width: 24px;
  height: 24px;
  background: none;
  border: none;
  color: #d1d5db;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  border-radius: 4px;
  transition: all 0.2s;
}

.delete-btn:hover {
  color: #ef4444;
  background: #fef2f2;
}

@media (min-width: 768px) {
  .messages-page {
    background: transparent;
    max-width: 900px;
    margin: 0;
  }

  .header {
    padding: 16px 0;
    margin-bottom: 16px;
    position: static;
    background: transparent;
    border-bottom: 2px solid #eee;
  }

  .header h2 {
    font-size: 20px;
  }

  .message-list {
    padding: 0;
    gap: 12px;
  }

  .message-item {
    padding: 20px;
    border-radius: 12px;
    transition: all 0.2s;
  }

  .message-item.unread {
    border-left-width: 4px;
  }

  .message-item:hover {
    box-shadow: 0 2px 8px rgba(0,0,0,0.06);
  }
}
</style>
