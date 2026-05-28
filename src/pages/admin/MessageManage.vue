<script setup lang="ts">
import { ref, onMounted, watch } from 'vue'
import { showToast, showSuccessToast, showDialog } from 'vant'
import { adminGetMessages, adminSendMessage, adminDeleteMessage, type Message } from '@/api/messages'
import { getAdminUserList } from '@/api/admin'

const list = ref<Message[]>([])
const loading = ref(false)
const showForm = ref(false)
const saving = ref(false)
const msgTitle = ref('')
const msgContent = ref('')
const msgType = ref('system')
const targetType = ref<'all' | 'user'>('all')
const userKeyword = ref('')
const userResults = ref<{ id: number; username: string }[]>([])
const selectedUser = ref<{ id: number; username: string } | null>(null)
const searchingUsers = ref(false)
let searchTimer: ReturnType<typeof setTimeout> | null = null

async function loadList() {
  loading.value = true
  try { const res = await adminGetMessages({ page: 1, size: 100 }); if (res.code === 0) list.value = res.data?.list || [] }
  finally { loading.value = false }
}

function openCreate() {
  msgTitle.value = ''; msgContent.value = ''; msgType.value = 'system'
  targetType.value = 'all'; userKeyword.value = ''; userResults.value = []; selectedUser.value = null
  showForm.value = true
}

function onUserSearch() {
  if (searchTimer) clearTimeout(searchTimer)
  if (!userKeyword.value.trim()) { userResults.value = []; return }
  searchTimer = setTimeout(async () => {
    searchingUsers.value = true
    try {
      const res = await getAdminUserList({ keyword: userKeyword.value.trim(), page: 1, size: 10 })
      if (res.code === 0) userResults.value = res.data?.list || []
    } finally { searchingUsers.value = false }
  }, 300)
}

function selectUser(u: { id: number; username: string }) {
  selectedUser.value = u
  userKeyword.value = u.username
  userResults.value = []
}

watch(userKeyword, () => { if (selectedUser.value && userKeyword.value !== selectedUser.value.username) selectedUser.value = null })

async function handleSubmit() {
  if (!msgTitle.value.trim()) { showToast('请输入标题'); return }
  if (!msgContent.value.trim()) { showToast('请输入内容'); return }
  if (targetType.value === 'user' && !selectedUser.value) { showToast('请选择目标用户'); return }
  saving.value = true
  try {
    const res = await adminSendMessage({
      type: msgType.value,
      title: msgTitle.value.trim(),
      content: msgContent.value.trim(),
      user_id: targetType.value === 'user' ? selectedUser.value!.id : null,
    })
    if (res.code === 0) { showSuccessToast('发送成功'); showForm.value = false; loadList() }
    else showToast(res.message || '操作失败')
  } catch { showToast('操作失败') }
  finally { saving.value = false }
}

async function handleDelete(id: number) {
  const ok = await showDialog({ title: '确认', message: '确定删除这条消息？' }).catch(() => false)
  if (!ok) return
  const res = await adminDeleteMessage(id)
  if (res.code === 0) { showSuccessToast('已删除'); loadList() }
}

function formatDate(d: string) { if (!d) return ''; return d.replace('T', ' ').slice(0, 19) }
function typeLabel(t: string) { return { system: '系统通知', announcement: '公告', reward: '奖励' }[t] || t }

onMounted(loadList)
</script>

<template>
  <div class="page">
    <div class="page-bar">
      <h1 class="page-title">消息管理</h1>
      <button class="btn btn-dark" @click="openCreate">发送消息</button>
    </div>

    <div v-if="loading" class="loading"><div class="spinner"></div></div>
    <div v-else-if="list.length === 0" class="empty">暂无消息</div>

    <div v-else class="list">
      <div v-for="item in list" :key="item.id" class="card">
        <div class="card-hd">
          <span class="cid">#{{ item.id }}</span>
          <span class="ch">{{ typeLabel(item.type) }}</span>
          <span v-if="item.user_id && item.username" class="ch ch-user">→ {{ item.username }}</span>
          <span v-else-if="!item.user_id" class="ch ch-all">全体</span>
        </div>
        <h3 class="mtt">{{ item.title }}</h3>
        <p class="ct">{{ item.content }}</p>
        <div class="card-ft">
          <span class="ctime">{{ formatDate(item.created_at) }}</span>
          <button class="btn btn-del-sm" @click="handleDelete(item.id)">删除</button>
        </div>
      </div>
    </div>

    <div v-if="showForm" class="overlay" @click.self="showForm = false">
      <div class="modal">
        <div class="modal-hd">
          <h2>发送系统消息</h2>
          <button class="close-btn" @click="showForm = false">&times;</button>
        </div>
        <div class="form-group">
          <label>类型</label>
          <select v-model="msgType">
            <option value="system">系统通知</option>
            <option value="announcement">公告</option>
          </select>
        </div>
        <div class="form-group">
          <label>发送对象</label>
          <div class="target-toggle">
            <button :class="['toggle-btn', targetType === 'all' && 'active']" @click="targetType = 'all'">全体用户</button>
            <button :class="['toggle-btn', targetType === 'user' && 'active']" @click="targetType = 'user'">指定用户</button>
          </div>
        </div>
        <div v-if="targetType === 'user'" class="form-group">
          <label>搜索用户</label>
          <div class="user-search">
            <input v-model="userKeyword" type="text" placeholder="输入用户名搜索..." @input="onUserSearch" />
            <div v-if="userResults.length > 0" class="user-dropdown">
              <div v-for="u in userResults" :key="u.id" class="user-option" @click="selectUser(u)">
                <span class="user-option-name">{{ u.username }}</span>
                <span class="user-option-id">#{{ u.id }}</span>
              </div>
            </div>
          </div>
          <span v-if="selectedUser" class="selected-hint">已选择: {{ selectedUser.username }} (#{{ selectedUser.id }})</span>
          <span v-else-if="searchingUsers" class="selected-hint">搜索中...</span>
        </div>
        <div class="form-group">
          <label>标题</label>
          <input v-model="msgTitle" type="text" placeholder="消息标题" maxlength="100" />
        </div>
        <div class="form-group">
          <label>内容</label>
          <textarea v-model="msgContent" rows="5" placeholder="消息内容..."></textarea>
        </div>
        <div class="modal-act">
          <button class="btn btn-ghost" @click="showForm = false">取消</button>
          <button class="btn btn-dark" :disabled="saving" @click="handleSubmit">{{ saving ? '发送中...' : '发送' }}</button>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.page { min-width: 0; }
.page-bar { display: flex; align-items: center; justify-content: space-between; margin-bottom: 20px; }
.page-title { font-size: 22px; font-weight: 700; color: #1a1a1a; margin: 0; letter-spacing: -.3px; }

.list { display: flex; flex-direction: column; gap: 12px; }
.card { background: #fff; border-radius: 14px; padding: 18px 20px; box-shadow: 0 1px 3px rgba(0,0,0,.04); }
.card-hd { display: flex; align-items: center; justify-content: space-between; margin-bottom: 10px; }
.cid { font-family: 'SF Mono','Cascadia Code',monospace; font-size: 12px; color: #bbb; font-weight: 600; }
.ch { font-size: 11px; padding: 3px 10px; border-radius: 6px; font-weight: 600; background: #f0f4ff; color: #4f6ef7; }
.ch-user { background: #ecfdf5; color: #10b981; }
.ch-all { background: #f5f5f5; color: #999; }
.mtt { font-size: 15px; font-weight: 600; color: #222; margin: 0 0 8px; }
.ct { font-size: 14px; color: #555; line-height: 1.6; margin: 0; white-space: pre-wrap; word-break: break-all; }
.card-ft { display: flex; align-items: center; justify-content: space-between; margin-top: 14px; }
.ctime { font-size: 12px; color: #bbb; }

.btn { padding: 5px 14px; border: none; border-radius: 7px; font-size: 12px; font-weight: 500; cursor: pointer; transition: all .15s; }
.btn-dark { padding: 9px 24px; background: #1a1a1a; color: #fff; border: none; border-radius: 10px; font-size: 13px; font-weight: 600; cursor: pointer; }
.btn-dark:hover { background: #333; }
.btn-dark:disabled { opacity: .5; cursor: not-allowed; }
.btn-del-sm { padding: 5px 14px; background: transparent; color: #ef4444; border: 1px solid #fce4ec; border-radius: 7px; font-size: 12px; cursor: pointer; }
.btn-del-sm:hover { background: #fef2f2; }
.btn-ghost { padding: 9px 24px; background: #f5f5f5; color: #666; border: none; border-radius: 10px; font-size: 13px; font-weight: 600; cursor: pointer; }

.overlay { position: fixed; inset: 0; background: rgba(0,0,0,.35); display: flex; align-items: center; justify-content: center; z-index: 1000; }
.modal { background: #fff; border-radius: 16px; padding: 24px; width: 90%; max-width: 460px; }
.modal-hd { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
.modal-hd h2 { font-size: 18px; font-weight: 700; color: #1a1a1a; margin: 0; }
.close-btn { width: 32px; height: 32px; border: none; background: #f5f5f5; border-radius: 50%; font-size: 20px; cursor: pointer; display: flex; align-items: center; justify-content: center; color: #666; }
.close-btn:hover { background: #e5e5e5; }
.form-group { margin-bottom: 16px; }
.form-group label { display: block; font-size: 13px; font-weight: 600; color: #333; margin-bottom: 6px; }
.form-group input, .form-group select, .form-group textarea { width: 100%; padding: 10px 14px; border: 1px solid #e5e5e5; border-radius: 10px; font-size: 14px; outline: none; box-sizing: border-box; }
.form-group input:focus, .form-group select:focus, .form-group textarea:focus { border-color: #aaa; }
.form-group textarea { resize: vertical; min-height: 120px; }
.modal-act { display: flex; gap: 10px; justify-content: flex-end; margin-top: 20px; }

.target-toggle { display: flex; gap: 8px; }
.toggle-btn { padding: 8px 18px; border: 1px solid #e5e5e5; border-radius: 8px; background: #fff; font-size: 13px; cursor: pointer; transition: all .15s; }
.toggle-btn.active { background: #1a1a1a; color: #fff; border-color: #1a1a1a; }

.user-search { position: relative; }
.user-dropdown { position: absolute; top: 100%; left: 0; right: 0; background: #fff; border: 1px solid #e5e5e5; border-radius: 8px; margin-top: 4px; max-height: 200px; overflow-y: auto; z-index: 10; box-shadow: 0 4px 12px rgba(0,0,0,.1); }
.user-option { padding: 10px 14px; cursor: pointer; display: flex; align-items: center; justify-content: space-between; font-size: 13px; }
.user-option:hover { background: #f5f5f5; }
.user-option-name { font-weight: 500; color: #222; }
.user-option-id { font-size: 11px; color: #bbb; font-family: monospace; }
.selected-hint { display: block; font-size: 12px; color: #10b981; margin-top: 6px; }
.empty { padding: 48px; text-align: center; color: #bbb; font-size: 14px; }
.loading { display: flex; justify-content: center; padding: 60px 0; }
.spinner { width: 30px; height: 30px; border: 3px solid #eee; border-top-color: #bbb; border-radius: 50%; animation: spin .6s linear infinite; }
@keyframes spin { to { transform: rotate(360deg); } }
</style>