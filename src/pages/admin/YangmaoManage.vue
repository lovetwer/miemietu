<script setup lang="ts">
import { ref, onMounted, watch } from 'vue'
import { getAdminYangmaoList, approveYangmao, rejectYangmao, adminDeleteYangmao } from '@/api/admin'
import type { Yangmao } from '@/types'

const list = ref<Yangmao[]>([])
const total = ref(0)
const page = ref(1)
const loading = ref(false)
const statusFilter = ref('')
const keyword = ref('')
const rejectId = ref(0)
const rejectReason = ref('')

const statusOptions = [
  { value: '', label: '全部' },
  { value: 'pending', label: '待审核' },
  { value: 'approved', label: '已通过' },
  { value: 'rejected', label: '已驳回' },
]

async function loadData() {
  loading.value = true
  try {
    const res = await getAdminYangmaoList({
      page: page.value,
      size: 20,
      status: statusFilter.value,
      keyword: keyword.value,
    })
    if (res.code === 0) {
      list.value = res.data.list
      total.value = res.data.total
    }
  } finally {
    loading.value = false
  }
}

async function handleApprove(id: number) {
  const res = await approveYangmao(id)
  if (res.code === 0) loadData()
}

async function handleReject(id: number) {
  rejectId.value = id
  rejectReason.value = ''
}

async function submitReject() {
  if (!rejectReason.value.trim()) return
  const res = await rejectYangmao(rejectId.value, rejectReason.value.trim())
  if (res.code === 0) {
    rejectId.value = 0
    loadData()
  }
}

async function handleDelete(id: number) {
  if (!confirm('确定删除？')) return
  const res = await adminDeleteYangmao(id)
  if (res.code === 0) loadData()
}

function statusLabel(s: string) {
  return { pending: '待审核', approved: '已通过', rejected: '已驳回', expired: '已过期' }[s] || s
}

watch([statusFilter, keyword], () => { page.value = 1; loadData() })
onMounted(loadData)
</script>

<template>
  <div class="page">
    <div class="page-bar">
      <h1 class="page-title">羊毛管理</h1>
      <span class="page-count" v-if="total">{{ total }} 条</span>
    </div>

    <div class="toolbar">
      <select v-model="statusFilter" class="filter-select">
        <option v-for="opt in statusOptions" :key="opt.value" :value="opt.value">{{ opt.label }}</option>
      </select>
      <div class="search-box">
        <svg class="search-icon" width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
        <input v-model="keyword" type="text" placeholder="搜索标题..." @keyup.enter="loadData" />
      </div>
    </div>

    <div v-if="loading" class="loading"><div class="spinner"></div></div>

    <div v-else class="table-card">
      <table class="table">
        <thead>
          <tr>
            <th style="width:56px">ID</th>
            <th>标题</th>
            <th style="width:90px">分类</th>
            <th style="width:100px">收益</th>
            <th style="width:100px">发布者</th>
            <th style="width:80px">状态</th>
            <th style="width:60px">浏览</th>
            <th style="width:130px">时间</th>
            <th style="width:150px">操作</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="item in list" :key="item.id" :class="{ 'row-new': item.status === 'pending' }">
            <td class="td-mono">{{ item.id }}</td>
            <td class="td-title">{{ item.title }}</td>
            <td><span class="tag">{{ item.category }}</span></td>
            <td><span class="tag tag-earn">{{ item.earnings }}</span></td>
            <td>{{ item.author_name }}</td>
            <td><span :class="['badge', 'b-' + item.status]">{{ statusLabel(item.status) }}</span></td>
            <td>{{ item.views }}</td>
            <td class="td-time">{{ item.created_at?.slice(0, 16) }}</td>
            <td class="td-act">
              <button v-if="item.status === 'pending'" class="btn btn-ok" @click="handleApprove(item.id)">通过</button>
              <button v-if="item.status === 'pending'" class="btn btn-warn" @click="handleReject(item.id)">驳回</button>
              <button class="btn btn-del" @click="handleDelete(item.id)">删除</button>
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

    <div v-if="rejectId" class="overlay" @click.self="rejectId = 0">
      <div class="modal">
        <h3>驳回原因</h3>
        <textarea v-model="rejectReason" rows="4" placeholder="请输入驳回原因"></textarea>
        <div class="modal-act">
          <button class="btn btn-ghost" @click="rejectId = 0">取消</button>
          <button class="btn btn-dark" @click="submitReject">确认驳回</button>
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
.row-new { background: #fefcf5; }
.td-mono { font-family: 'SF Mono', 'Cascadia Code', monospace; font-size: 12px; color: #999; }
.td-title { max-width: 220px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-weight: 500; color: #222; }
.td-time { white-space: nowrap; color: #999; font-size: 12px; }
.td-act { display: flex; gap: 6px; }

.tag { display: inline-block; padding: 3px 10px; border-radius: 6px; font-size: 11px; font-weight: 600; background: #f5f5f5; color: #666; }
.tag-earn { background: #f2f7fc; color: #3b7ddd; }
.badge { font-size: 11px; padding: 3px 10px; border-radius: 6px; font-weight: 600; }
.b-pending { background: #fff8ed; color: #e67e22; }
.b-approved { background: #ecfdf5; color: #10b981; }
.b-rejected { background: #fef2f2; color: #ef4444; }
.b-expired { background: #f5f5f5; color: #999; }

.btn { padding: 5px 14px; border: none; border-radius: 7px; font-size: 12px; font-weight: 500; cursor: pointer; transition: all .15s; }
.btn-ok { background: #ecfdf5; color: #10b981; }
.btn-ok:hover { background: #d1fae5; }
.btn-warn { background: #fff8ed; color: #e67e22; }
.btn-warn:hover { background: #fef3c7; }
.btn-del { background: #fef2f2; color: #ef4444; }
.btn-del:hover { background: #fce4ec; }
.btn-dark { padding: 9px 24px; background: #1a1a1a; color: #fff; border: none; border-radius: 10px; font-size: 13px; font-weight: 600; cursor: pointer; }
.btn-ghost { padding: 9px 24px; background: #f5f5f5; color: #666; border: none; border-radius: 10px; font-size: 13px; font-weight: 600; cursor: pointer; }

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
.modal { background: #fff; border-radius: 16px; padding: 24px; width: 90%; max-width: 400px; }
.modal h3 { font-size: 16px; font-weight: 700; color: #1a1a1a; margin: 0 0 14px; }
.modal textarea { width: 100%; padding: 10px 14px; border: 1px solid #e5e5e5; border-radius: 10px; font-size: 14px; resize: vertical; outline: none; box-sizing: border-box; margin-bottom: 16px; }
.modal textarea:focus { border-color: #aaa; }
.modal-act { display: flex; gap: 10px; justify-content: flex-end; }
</style>