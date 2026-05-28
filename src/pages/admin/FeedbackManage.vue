<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { showToast, showSuccessToast, showDialog } from 'vant'
import { getAdminFeedbacks, replyFeedback, deleteAdminFeedback } from '@/api/userFeedback'
import type { UserFeedback } from '@/api/userFeedback'

const list = ref<UserFeedback[]>([])
const loading = ref(false)
const page = ref(1)
const total = ref(0)
const statusFilter = ref<number | ''>('')
const showReplyDialog = ref(false)
const currentFeedback = ref<UserFeedback | null>(null)
const replyContent = ref('')
const replying = ref(false)

const statusMap: Record<number, { label: string; cls: string }> = {
  0: { label: '待处理', cls: 'st-warn' },
  1: { label: '已回复', cls: 'st-ok' },
}

const typeMap: Record<string, string> = {
  suggestion: '功能建议',
  bug: '问题反馈',
  content: '内容举报',
  other: '其他',
}

async function loadList() {
  loading.value = true
  try {
    const res = await getAdminFeedbacks({
      page: page.value,
      size: 20,
      status: statusFilter.value === '' ? undefined : statusFilter.value,
    })
    if (res.code === 0) { list.value = res.data.list; total.value = res.data.total }
  } finally { loading.value = false }
}

function openReply(fb: UserFeedback) {
  currentFeedback.value = fb
  replyContent.value = fb.reply || ''
  showReplyDialog.value = true
}

async function handleReply() {
  if (!currentFeedback.value) return
  if (!replyContent.value.trim()) { showToast('请输入回复内容'); return }
  replying.value = true
  try {
    const res = await replyFeedback(currentFeedback.value.id, replyContent.value.trim())
    if (res.code === 0) { showSuccessToast('回复成功'); showReplyDialog.value = false; loadList() }
    else showToast(res.message || '回复失败')
  } catch { showToast('回复失败') }
  finally { replying.value = false }
}

async function handleDelete(id: number) {
  const confirmed = await showDialog({ title: '确认删除', message: '确定要删除这条反馈吗？', confirmButtonColor: '#ef4444' }).catch(() => false)
  if (!confirmed) return
  const res = await deleteAdminFeedback(id)
  if (res.code === 0) { showSuccessToast('已删除'); loadList() }
  else showToast(res.message || '删除失败')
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
  return dateStr.slice(0, 10)
}

function onStatusChange() { page.value = 1; loadList() }
onMounted(loadList)
</script>

<template>
  <div class="page">
    <div class="page-bar">
      <h1 class="page-title">反馈管理</h1>
      <select v-model="statusFilter" class="sel" @change="onStatusChange">
        <option value="">全部状态</option>
        <option :value="0">待处理</option>
        <option :value="1">已回复</option>
      </select>
    </div>

    <div v-if="loading" class="loading"><div class="spinner"></div></div>
    <div v-else-if="list.length === 0" class="empty">暂无反馈</div>

    <div v-else class="list">
      <div v-for="item in list" :key="item.id" class="card">
        <div class="card-hd">
          <div class="card-user">
            <span class="uname">{{ item.username || '匿名用户' }}</span>
            <span class="utype">{{ typeMap[item.type] || item.type }}</span>
          </div>
          <span :class="['st', statusMap[item.status]?.cls]">{{ statusMap[item.status]?.label }}</span>
        </div>
        <p class="card-ct">{{ item.content }}</p>
        <div v-if="item.contact" class="card-contact">联系方式：{{ item.contact }}</div>
        <div v-if="item.reply" class="card-reply">
          <span class="rlbl">管理员回复：</span>
          <p>{{ item.reply }}</p>
        </div>
        <div class="card-ft">
          <span class="ctime">{{ formatDate(item.created_at) }}</span>
          <div class="cact">
            <button class="btn btn-dark-sm" @click="openReply(item)">{{ item.reply ? '修改回复' : '回复' }}</button>
            <button class="btn btn-del-sm" @click="handleDelete(item.id)">删除</button>
          </div>
        </div>
      </div>
    </div>

    <van-popup v-if="showReplyDialog" :show="showReplyDialog" position="center" round @update:show="showReplyDialog = $event">
      <div class="reply-pop">
        <h3>回复反馈</h3>
        <div class="orig">
          <span class="orig-lbl">用户反馈：</span>
          <p>{{ currentFeedback?.content }}</p>
        </div>
        <textarea v-model="replyContent" class="ta" placeholder="输入回复内容" rows="4"></textarea>
        <div class="pop-act">
          <button class="btn btn-ghost" @click="showReplyDialog = false">取消</button>
          <button class="btn btn-dark" :disabled="replying" @click="handleReply">{{ replying ? '回复中...' : '确认回复' }}</button>
        </div>
      </div>
    </van-popup>
  </div>
</template>

<style scoped>
.page { min-width: 0; }
.page-bar { display: flex; align-items: center; justify-content: space-between; margin-bottom: 20px; }
.page-title { font-size: 22px; font-weight: 700; color: #1a1a1a; margin: 0; letter-spacing: -.3px; }
.sel { padding: 9px 14px; border: 1px solid #e5e5e5; border-radius: 10px; font-size: 13px; background: #fff; color: #333; outline: none; cursor: pointer; }
.sel:focus { border-color: #aaa; }

.list { display: flex; flex-direction: column; gap: 12px; }
.card { background: #fff; border-radius: 14px; padding: 18px 20px; box-shadow: 0 1px 3px rgba(0,0,0,.04); }
.card-hd { display: flex; align-items: center; justify-content: space-between; margin-bottom: 12px; }
.card-user { display: flex; align-items: center; gap: 8px; }
.uname { font-size: 14px; font-weight: 600; color: #222; }
.utype { font-size: 11px; padding: 2px 8px; background: #f5f5f5; border-radius: 5px; color: #888; }
.st { font-size: 11px; padding: 3px 10px; border-radius: 6px; font-weight: 600; }
.st-warn { background: #fff8ed; color: #e67e22; }
.st-ok { background: #ecfdf5; color: #10b981; }
.card-ct { font-size: 14px; color: #444; line-height: 1.6; margin: 0 0 12px; }
.card-contact { font-size: 12px; color: #888; margin-bottom: 12px; padding: 8px 12px; background: #fafafa; border-radius: 8px; }
.card-reply { margin-bottom: 12px; padding: 12px; background: #f9fafb; border-radius: 10px; border-left: 3px solid #e5e5e5; }
.rlbl { font-size: 12px; color: #888; font-weight: 500; }
.card-reply p { font-size: 13px; color: #555; line-height: 1.5; margin: 4px 0 0; }
.card-ft { display: flex; align-items: center; justify-content: space-between; }
.ctime { font-size: 12px; color: #bbb; }
.cact { display: flex; gap: 8px; }

.btn { padding: 5px 14px; border: none; border-radius: 7px; font-size: 12px; font-weight: 500; cursor: pointer; transition: all .15s; }
.btn-dark-sm { padding: 5px 14px; background: #1a1a1a; color: #fff; border: none; border-radius: 7px; font-size: 12px; cursor: pointer; }
.btn-dark-sm:hover { background: #333; }
.btn-del-sm { padding: 5px 14px; background: transparent; color: #ef4444; border: 1px solid #fce4ec; border-radius: 7px; font-size: 12px; cursor: pointer; }
.btn-del-sm:hover { background: #fef2f2; }
.btn-dark { padding: 9px 24px; background: #1a1a1a; color: #fff; border: none; border-radius: 10px; font-size: 13px; font-weight: 600; cursor: pointer; }
.btn-dark:disabled { opacity: .5; cursor: not-allowed; }
.btn-ghost { padding: 9px 24px; background: #f5f5f5; color: #666; border: none; border-radius: 10px; font-size: 13px; font-weight: 600; cursor: pointer; }

.reply-pop { width: 360px; padding: 20px; }
.reply-pop h3 { font-size: 16px; font-weight: 700; color: #1a1a1a; margin: 0 0 16px; text-align: center; }
.orig { background: #fafafa; border-radius: 10px; padding: 12px; margin-bottom: 16px; }
.orig-lbl { font-size: 12px; color: #888; }
.orig p { font-size: 13px; color: #555; line-height: 1.5; margin: 4px 0 0; }
.ta { width: 100%; padding: 10px 14px; border: 1px solid #e5e5e5; border-radius: 10px; font-size: 14px; outline: none; resize: none; box-sizing: border-box; }
.ta:focus { border-color: #aaa; }
.pop-act { display: flex; gap: 10px; margin-top: 16px; }
.pop-act .btn { flex: 1; height: 40px; display: flex; align-items: center; justify-content: center; }
.empty { padding: 48px; text-align: center; color: #bbb; font-size: 14px; }
.loading { display: flex; justify-content: center; padding: 60px 0; }
.spinner { width: 30px; height: 30px; border: 3px solid #eee; border-top-color: #bbb; border-radius: 50%; animation: spin .6s linear infinite; }
@keyframes spin { to { transform: rotate(360deg); } }
</style>