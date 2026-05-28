<script setup lang="ts">
import { ref, onMounted, watch } from 'vue'
import { showToast, showSuccessToast } from 'vant'
import { getAdminUserList, banUser, updateUserRole } from '@/api/admin'
import { adminSendMessage } from '@/api/messages'
import { useAuthStore } from '@/stores/auth'
import type { User } from '@/types'

const authStore = useAuthStore()
const list = ref<User[]>([])
const total = ref(0)
const page = ref(1)
const loading = ref(false)
const keyword = ref('')
const statusFilter = ref('')

const showMsgModal = ref(false)
const msgTarget = ref<User | null>(null)
const msgTitle = ref('')
const msgContent = ref('')
const sendingMsg = ref(false)

async function loadData() {
  loading.value = true
  try {
    const res = await getAdminUserList({
      page: page.value,
      size: 20,
      keyword: keyword.value,
      status: statusFilter.value,
    })
    if (res.code === 0) {
      list.value = res.data.list
      total.value = res.data.total
    }
  } finally {
    loading.value = false
  }
}

async function handleBan(id: number) {
  const res = await banUser(id)
  if (res.code === 0) loadData()
}

async function handleRoleChange(id: number, newRole: string) {
  const res = await updateUserRole(id, newRole)
  if (res.code === 0) loadData()
}

function openSendMessage(u: User) {
  msgTarget.value = u
  msgTitle.value = ''
  msgContent.value = ''
  showMsgModal.value = true
}

async function doSendMessage() {
  if (!msgTarget.value || !msgTitle.value.trim() || !msgContent.value.trim()) return
  sendingMsg.value = true
  try {
    const res = await adminSendMessage({
      type: 'system',
      title: msgTitle.value.trim(),
      content: msgContent.value.trim(),
      user_id: msgTarget.value.id,
    })
    if (res.code === 0) { showSuccessToast('已发送'); showMsgModal.value = false }
    else showToast(res.message || '发送失败')
  } catch { showToast('发送失败') }
  finally { sendingMsg.value = false }
}

watch([keyword, statusFilter], () => { page.value = 1; loadData() })
onMounted(loadData)
</script>

<template>
  <div class="page">
    <div class="page-bar">
      <h1 class="page-title">用户管理</h1>
      <span class="page-count" v-if="total">{{ total }} 个用户</span>
    </div>

    <div class="toolbar">
      <select v-model="statusFilter" class="filter-select">
        <option value="">全部状态</option>
        <option value="1">正常</option>
        <option value="0">已封禁</option>
      </select>
      <div class="search-box">
        <svg class="search-icon" width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
        <input v-model="keyword" type="text" placeholder="搜索用户名/邮箱..." @keyup.enter="loadData" />
      </div>
    </div>

    <div v-if="loading" class="loading"><div class="spinner"></div></div>

    <div v-else class="table-card">
      <table class="table">
        <thead>
          <tr>
            <th style="width:56px">ID</th>
            <th>用户名</th>
            <th>邮箱</th>
            <th style="width:90px">角色</th>
            <th style="width:80px">状态</th>
            <th style="width:130px">注册时间</th>
            <th style="width:180px">操作</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="u in list" :key="u.id">
            <td class="td-mono">{{ u.id }}</td>
            <td class="td-name">{{ u.username }}</td>
            <td>{{ u.email }}</td>
            <td>
              <span :class="['badge', u.role === 'admin' ? 'b-admin' : 'b-user']">
                {{ u.role === 'admin' ? '管理员' : '用户' }}
              </span>
            </td>
            <td>
              <span :class="['badge', u.status === 1 ? 'b-approved' : 'b-rejected']">
                {{ u.status === 1 ? '正常' : '已封禁' }}
              </span>
            </td>
            <td class="td-time">{{ u.created_at?.slice(0, 16) }}</td>
            <td class="td-act">
              <button
                v-if="u.id !== authStore.user?.id"
                class="btn btn-msg"
                @click="openSendMessage(u)"
              >发消息</button>
              <button
                v-if="u.id !== authStore.user?.id"
                :class="['btn', u.status === 1 ? 'btn-warn' : 'btn-ok']"
                @click="handleBan(u.id)"
              >{{ u.status === 1 ? '封禁' : '解封' }}</button>
              <button
                v-if="u.id !== authStore.user?.id"
                class="btn btn-info"
                @click="handleRoleChange(u.id, u.role === 'admin' ? 'user' : 'admin')"
              >{{ u.role === 'admin' ? '设为用户' : '设为管理员' }}</button>
            </td>
          </tr>
        </tbody>
      </table>

      <div v-if="list.length === 0" class="empty">暂无数据</div>

      <div class="pager" v-if="total > 20">
        <button :disabled="page <= 1" @click="page--; loadData()">上一页</button>
        <span class="pager-num">{{ page }} / {{ Math.ceil(total / 20) }}</span>
        <button :disabled="page >= Math.ceil(total / 20)" @click="page++; loadData()">下一页</button>
      </div>
    </div>

    <div v-if="showMsgModal" class="overlay" @click.self="showMsgModal = false">
      <div class="modal">
        <div class="modal-hd">
          <h2>发送消息给 {{ msgTarget?.username }}</h2>
          <button class="close-btn" @click="showMsgModal = false">&times;</button>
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
          <button class="btn btn-ghost" @click="showMsgModal = false">取消</button>
          <button class="btn btn-dark" :disabled="sendingMsg || !msgTitle.trim() || !msgContent.trim()" @click="doSendMessage">{{ sendingMsg ? '发送中...' : '发送' }}</button>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.page { min-width: 0; }
.page-bar { display: flex; align-items: baseline; gap: 12px; margin-bottom: 20px; }
.page-title { font-size: 22px; font-weight: 700; color: #1a1a1a; margin: 0; letter-spacing: -.3px; }
.page-count { font-size: 13px; color: #aaa; }

.toolbar { display: flex; gap: 12px; margin-bottom: 16px; }
.filter-select { padding: 9px 14px; border: 1px solid #e5e5e5; border-radius: 10px; font-size: 13px; background: #fff; color: #333; outline: none; cursor: pointer; }
.filter-select:focus { border-color: #aaa; }
.search-box { flex: 1; max-width: 280px; position: relative; }
.search-box input { width: 100%; padding: 9px 14px 9px 38px; border: 1px solid #e5e5e5; border-radius: 10px; font-size: 13px; outline: none; box-sizing: border-box; background: #fff; }
.search-box input:focus { border-color: #aaa; }
.search-icon { position: absolute; left: 13px; top: 50%; transform: translateY(-50%); color: #bbb; }

.table-card { background: #fff; border-radius: 14px; overflow: hidden; box-shadow: 0 1px 3px rgba(0,0,0,.04); }
.table { width: 100%; border-collapse: collapse; font-size: 13px; }
.table th { padding: 13px 16px; text-align: left; font-size: 11px; font-weight: 600; color: #999; text-transform: uppercase; letter-spacing: .5px; background: #fafafa; border-bottom: 1px solid #f0f0f0; white-space: nowrap; }
.table td { padding: 13px 16px; border-bottom: 1px solid #f5f5f5; color: #444; }
.table tbody tr:hover { background: #fafafa; }
.td-mono { font-family: 'SF Mono', 'Cascadia Code', monospace; font-size: 12px; color: #999; }
.td-name { font-weight: 500; color: #222; }
.td-time { white-space: nowrap; color: #999; font-size: 12px; }
.td-act { display: flex; gap: 6px; }

.badge { font-size: 11px; padding: 3px 10px; border-radius: 6px; font-weight: 600; }
.b-admin { background: #fff8ed; color: #e67e22; }
.b-user { background: #f5f5f5; color: #666; }
.b-approved { background: #ecfdf5; color: #10b981; }
.b-rejected { background: #fef2f2; color: #ef4444; }

.btn { padding: 5px 14px; border: none; border-radius: 7px; font-size: 12px; font-weight: 500; cursor: pointer; transition: all .15s; }
.btn-ok { background: #ecfdf5; color: #10b981; }
.btn-ok:hover { background: #d1fae5; }
.btn-warn { background: #fff8ed; color: #e67e22; }
.btn-warn:hover { background: #fef3c7; }
.btn-info { background: #f0f4ff; color: #4f6ef7; }
.btn-info:hover { background: #e0e7ff; }

.btn-msg { background: #f0f4ff; color: #4f6ef7; }
.btn-msg:hover { background: #e0e7ff; }

.pager { display: flex; align-items: center; justify-content: center; gap: 16px; padding: 16px; }
.pager button { padding: 7px 16px; border: 1px solid #e5e5e5; border-radius: 8px; background: #fff; cursor: pointer; font-size: 13px; color: #555; }
.pager button:hover:not(:disabled) { border-color: #aaa; }
.pager button:disabled { opacity: .4; cursor: not-allowed; }
.pager-num { font-size: 13px; font-weight: 600; color: #333; }
.empty { padding: 48px; text-align: center; color: #bbb; font-size: 14px; }
.loading { display: flex; justify-content: center; padding: 60px 0; }
.spinner { width: 30px; height: 30px; border: 3px solid #eee; border-top-color: #bbb; border-radius: 50%; animation: spin .6s linear infinite; }
@keyframes spin { to { transform: rotate(360deg); } }

.overlay { position: fixed; inset: 0; background: rgba(0,0,0,.35); display: flex; align-items: center; justify-content: center; z-index: 1000; }
.modal { background: #fff; border-radius: 16px; padding: 24px; width: 90%; max-width: 460px; }
.modal-hd { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
.modal-hd h2 { font-size: 18px; font-weight: 700; color: #1a1a1a; margin: 0; }
.close-btn { width: 32px; height: 32px; border: none; background: #f5f5f5; border-radius: 50%; font-size: 20px; cursor: pointer; display: flex; align-items: center; justify-content: center; color: #666; }
.close-btn:hover { background: #e5e5e5; }
.form-group { margin-bottom: 16px; }
.form-group label { display: block; font-size: 13px; font-weight: 600; color: #333; margin-bottom: 6px; }
.form-group input, .form-group textarea { width: 100%; padding: 10px 14px; border: 1px solid #e5e5e5; border-radius: 10px; font-size: 14px; outline: none; box-sizing: border-box; }
.form-group input:focus, .form-group textarea:focus { border-color: #aaa; }
.form-group textarea { resize: vertical; min-height: 120px; }
.modal-act { display: flex; gap: 10px; justify-content: flex-end; margin-top: 20px; }
.btn-ghost { padding: 9px 24px; background: #f5f5f5; color: #666; border: none; border-radius: 10px; font-size: 13px; font-weight: 600; cursor: pointer; }
.btn-dark { padding: 9px 24px; background: #1a1a1a; color: #fff; border: none; border-radius: 10px; font-size: 13px; font-weight: 600; cursor: pointer; }
.btn-dark:hover { background: #333; }
.btn-dark:disabled { opacity: .5; cursor: not-allowed; }
</style>