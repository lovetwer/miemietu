<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { showToast, showSuccessToast } from 'vant'
import { useAuthStore } from '@/stores/auth'
import { useRouter } from 'vue-router'
import {
  getPddInvites,
  createPddInvite,
  deletePddInvite,
  copyPddInvite,
} from '@/api/pddInvites'
import type { PddInvite } from '@/api/pddInvites'

const authStore = useAuthStore()
const router = useRouter()

const inviteCode = ref('')
const description = ref('')
const list = ref<PddInvite[]>([])
const loading = ref(false)
const submitting = ref(false)
const showPublishDialog = ref(false)
const page = ref(1)
const total = ref(0)

// 删除确认弹窗
const showDeleteDialog = ref(false)
const deleteId = ref<number | null>(null)

async function loadList() {
  loading.value = true
  try {
    const res = await getPddInvites({ page: page.value, size: 50 })
    if (res.code === 0) {
      list.value = res.data.list
      total.value = res.data.total
    }
  } finally {
    loading.value = false
  }
}

async function handleSubmit() {
  if (!authStore.isLoggedIn) {
    showToast('请先登录')
    router.push('/login')
    return
  }
  if (!inviteCode.value.trim()) {
    showToast('请输入邀请码')
    return
  }

  submitting.value = true
  try {
    const res = await createPddInvite({
      invite_code: inviteCode.value.trim(),
      description: '',
    })
    if (res.code === 0) {
      showSuccessToast('发布成功')
      inviteCode.value = ''
      showPublishDialog.value = false
      loadList()
    } else {
      showToast(res.message || '发布失败')
    }
  } catch {
    showToast('网络错误')
  } finally {
    submitting.value = false
  }
}

async function handleCopy(item: PddInvite) {
  try {
    if (navigator.clipboard && typeof navigator.clipboard.writeText === 'function') {
      await navigator.clipboard.writeText(item.invite_code)
    } else {
      const input = document.createElement('input')
      input.value = item.invite_code
      document.body.appendChild(input)
      input.select()
      document.execCommand('copy')
      document.body.removeChild(input)
    }
    await copyPddInvite(item.id)
    showSuccessToast('已复制')
    item.copies++
  } catch {
    showToast('复制失败')
  }
}

function handleDeleteClick(id: number) {
  deleteId.value = id
  showDeleteDialog.value = true
}

async function handleConfirmDelete() {
  if (deleteId.value === null) return
  showDeleteDialog.value = false
  const res = await deletePddInvite(deleteId.value)
  if (res.code === 0) {
    showSuccessToast('已删除')
    loadList()
  } else {
    showToast(res.message || '删除失败')
  }
  deleteId.value = null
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

onMounted(loadList)
</script>

<template>
  <div class="page">
    <!-- 简单头部 -->
    <div class="header">
      <h2>百亿补贴组队</h2>
      <button class="publish-btn" @click="showPublishDialog = true">+ 发布</button>
    </div>

    <!-- 列表 -->
    <div v-if="loading" class="loading">加载中...</div>

    <div v-else-if="list.length === 0" class="empty">
      <p>暂无邀请码</p>
      <button @click="showPublishDialog = true">发布第一条</button>
    </div>

    <div v-else class="list">
      <div v-for="item in list" :key="item.id" class="card">
        <div class="card-header">
          <span class="user">{{ item.username || '匿名' }}</span>
          <span class="time">{{ formatTime(item.created_at) }}</span>
        </div>
        <div class="code-row">
          <code>{{ item.invite_code }}</code>
          <button class="copy" @click="handleCopy(item)">复制</button>
        </div>
        <div v-if="item.description" class="desc">{{ item.description }}</div>
        <div class="card-footer">
          <span>{{ item.copies }}次复制</span>
          <button
            v-if="authStore.user?.id === item.user_id || authStore.isAdmin"
            class="delete"
            @click="handleDeleteClick(item.id)"
          >删除</button>
        </div>
      </div>
    </div>

    <!-- 发布弹窗 -->
    <div v-if="showPublishDialog" class="modal-overlay" @click.self="showPublishDialog = false">
      <div class="modal-bottom">
        <div class="modal-handle"></div>
        <h3>发布邀请码</h3>
        <input v-model="inviteCode" placeholder="输入邀请码" maxlength="100" />
        <div class="btn-row">
          <button class="cancel" @click="showPublishDialog = false">取消</button>
          <button class="submit" :disabled="submitting" @click="handleSubmit">
            {{ submitting ? '发布中...' : '发布' }}
          </button>
        </div>
      </div>
    </div>

    <!-- 删除确认弹窗 -->
    <div v-if="showDeleteDialog" class="modal-overlay" @click.self="showDeleteDialog = false">
      <div class="modal-dialog">
        <h4>提示</h4>
        <p>确定删除这条邀请码吗？</p>
        <div class="dialog-btns">
          <button class="dialog-cancel" @click="showDeleteDialog = false">取消</button>
          <button class="dialog-confirm" @click="handleConfirmDelete">删除</button>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.page {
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
  color: #333;
}

.publish-btn {
  padding: 6px 14px;
  background: #55BB8A;
  color: #fff;
  border: none;
  border-radius: 6px;
  font-size: 13px;
  cursor: pointer;
}

.publish-btn:active {
  opacity: 0.8;
}

.loading {
  text-align: center;
  padding: 40px;
  color: #999;
  font-size: 14px;
}

.empty {
  text-align: center;
  padding: 60px 20px;
  color: #999;
}

.empty p {
  margin-bottom: 12px;
}

.empty button {
  padding: 8px 20px;
  background: #55BB8A;
  color: #fff;
  border: none;
  border-radius: 6px;
  font-size: 14px;
  cursor: pointer;
}

.list {
  padding: 12px 16px;
}

.card {
  background: #fff;
  border-radius: 10px;
  padding: 14px;
  margin-bottom: 10px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  margin-bottom: 10px;
}

.user {
  font-size: 14px;
  font-weight: 500;
  color: #333;
}

.time {
  font-size: 12px;
  color: #999;
}

.code-row {
  display: flex;
  align-items: center;
  gap: 10px;
  background: #f8f9fa;
  padding: 10px 12px;
  border-radius: 8px;
  margin-bottom: 8px;
}

.code-row code {
  flex: 1;
  font-size: 14px;
  color: #333;
  word-break: break-all;
  font-family: monospace;
}

.copy {
  flex-shrink: 0;
  padding: 5px 12px;
  background: #55BB8A;
  color: #fff;
  border: none;
  border-radius: 5px;
  font-size: 12px;
  cursor: pointer;
}

.copy:active {
  opacity: 0.8;
}

.desc {
  font-size: 13px;
  color: #666;
  margin-bottom: 8px;
  line-height: 1.4;
}

.card-footer {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-size: 12px;
  color: #999;
}

.delete {
  padding: 4px 10px;
  background: none;
  border: 1px solid #e74c3c;
  color: #e74c3c;
  border-radius: 4px;
  font-size: 12px;
  cursor: pointer;
}

/* 弹窗 */
.popup-content {
  padding: 20px 16px 28px;
}

.popup-content h3 {
  font-size: 16px;
  font-weight: 600;
  text-align: center;
  margin-bottom: 16px;
  color: #333;
}

.popup-content input,
.popup-content textarea {
  width: 100%;
  padding: 10px 12px;
  border: 1px solid #ddd;
  border-radius: 8px;
  font-size: 14px;
  margin-bottom: 12px;
  box-sizing: border-box;
  outline: none;
  font-family: inherit;
}

.popup-content input:focus,
.popup-content textarea:focus {
  border-color: #55BB8A;
}

.popup-content textarea {
  resize: none;
}

.btn-row {
  display: flex;
  gap: 10px;
  margin-top: 4px;
}

.cancel {
  flex: 1;
  height: 44px;
  background: #f5f5f5;
  color: #666;
  border: none;
  border-radius: 8px;
  font-size: 15px;
  cursor: pointer;
}

.submit {
  flex: 1;
  height: 44px;
  background: #55BB8A;
  color: #fff;
  border: none;
  border-radius: 8px;
  font-size: 15px;
  cursor: pointer;
}

.submit:disabled {
  opacity: 0.6;
}

/* 弹窗遮罩 */
.modal-overlay {
  position: fixed;
  inset: 0;
  background: rgba(0, 0, 0, 0.5);
  z-index: 1000;
  display: flex;
  align-items: flex-end;
  justify-content: center;
}

/* 底部弹窗 */
.modal-bottom {
  width: 100%;
  max-width: 480px;
  background: #fff;
  border-radius: 16px 16px 0 0;
  padding: 12px 16px 28px;
  animation: slideUp 0.2s ease;
}

@keyframes slideUp {
  from { transform: translateY(100%); }
  to { transform: translateY(0); }
}

.modal-handle {
  width: 36px;
  height: 4px;
  background: #ddd;
  border-radius: 2px;
  margin: 0 auto 12px;
}

.modal-bottom h3 {
  font-size: 16px;
  font-weight: 600;
  text-align: center;
  margin-bottom: 16px;
  color: #333;
}

.modal-bottom input {
  width: 100%;
  padding: 10px 12px;
  border: 1px solid #ddd;
  border-radius: 8px;
  font-size: 14px;
  margin-bottom: 16px;
  box-sizing: border-box;
  outline: none;
}

.modal-bottom input:focus {
  border-color: #55BB8A;
}

/* 中间确认弹窗 */
.modal-dialog {
  position: absolute;
  top: 50%;
  left: 50%;
  transform: translate(-50%, -50%);
  width: 280px;
  background: #fff;
  border-radius: 16px;
  text-align: center;
  animation: scaleIn 0.15s ease;
}

@keyframes scaleIn {
  from { transform: translate(-50%, -50%) scale(0.9); opacity: 0; }
  to { transform: translate(-50%, -50%) scale(1); opacity: 1; }
}

.modal-dialog h4 {
  font-size: 17px;
  font-weight: 600;
  color: #1f1f1f;
  padding: 24px 20px 8px;
  margin: 0;
}

.modal-dialog p {
  font-size: 14px;
  color: #666;
  padding: 0 20px 20px;
  margin: 0;
  line-height: 1.5;
}

.dialog-btns {
  display: flex;
  border-top: 1px solid #eee;
}

.dialog-btns button {
  flex: 1;
  height: 48px;
  border: none;
  background: none;
  font-size: 16px;
  cursor: pointer;
}

.dialog-cancel {
  color: #666;
  border-right: 1px solid #eee;
}

.dialog-confirm {
  color: #e74c3c;
  font-weight: 600;
}

@media (min-width: 768px) {
  .page {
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

  .list {
    padding: 0;
    display: grid;
    grid-template-columns: repeat(2, 1fr);
    gap: 16px;
  }

  .card {
    padding: 20px;
    border-radius: 12px;
    margin-bottom: 0;
    transition: all 0.2s;
  }

  .card:hover {
    box-shadow: 0 2px 8px rgba(0,0,0,0.06);
  }
}
</style>
