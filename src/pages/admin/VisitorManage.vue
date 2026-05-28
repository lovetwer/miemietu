<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import { getVisitorStats, getVisitorList, type VisitorStats, type VisitorItem } from '@/api/admin'

const stats = ref<VisitorStats | null>(null)
const visitorList = ref<VisitorItem[]>([])
const loading = ref(true)
const listLoading = ref(false)
const currentDate = ref(new Date().toISOString().split('T')[0])
const page = ref(1)
const pageSize = ref(20)
const total = ref(0)
const pickerRef = ref<HTMLInputElement | null>(null)

function triggerPicker() {
  pickerRef.value?.showPicker?.()
  pickerRef.value?.click?.()
}

async function loadStats() {
  loading.value = true
  try {
    const res = await getVisitorStats(currentDate.value)
    if (res.code === 0) stats.value = res.data
  } finally {
    loading.value = false
  }
}

async function loadList() {
  listLoading.value = true
  try {
    const res = await getVisitorList({ page: page.value, size: pageSize.value, date: currentDate.value })
    if (res.code === 0) {
      visitorList.value = res.data.list
      total.value = res.data.total
    }
  } finally {
    listLoading.value = false
  }
}

function onDateChange() { loadStats(); page.value = 1; loadList() }
function onPageChange(p: number) { page.value = p; loadList() }

const maxHourlyCount = computed(() => {
  if (!stats.value?.hourlyStats.length) return 1
  return Math.max(...stats.value.hourlyStats.map(h => h.count))
})

function getBarWidth(count: number): string {
  return `${(count / maxHourlyCount.value) * 100}%`
}

onMounted(() => { loadStats(); loadList() })
</script>

<template>
  <div class="page">
    <div class="page-bar">
      <h1 class="page-title">访客统计</h1>
      <div class="date-pick" @click="triggerPicker">
        <input ref="pickerRef" type="date" :value="currentDate" @change="(e) => { currentDate = (e.target as HTMLInputElement).value; onDateChange() }" class="date-inp" />
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2" ry="2"/><line x1="16" x2="16" y1="2" y2="6"/><line x1="8" x2="8" y1="2" y2="6"/><line x1="3" x2="21" y1="10" y2="10"/></svg>
      </div>
    </div>

    <div v-if="loading" class="loading"><div class="spinner"></div></div>

    <template v-else-if="stats">
      <div class="stats-grid">
        <div class="stat-card">
          <div class="stat-icon" style="background:#f0f4ff;color:#4f6ef7">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M2 12s3-7 10-7 10 7 10 7-3 7-10 7-10-7-10-7Z"/><circle cx="12" cy="12" r="3"/></svg>
          </div>
          <div class="stat-body"><div class="stat-num">{{ stats.todayVisitors }}</div><div class="stat-lbl">今日访客数（去重IP）</div></div>
        </div>
        <div class="stat-card">
          <div class="stat-icon" style="background:#ecfdf5;color:#10b981">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><line x1="19" x2="19" y1="8" y2="14"/><line x1="22" x2="16" y1="11" y2="11"/></svg>
          </div>
          <div class="stat-body"><div class="stat-num">{{ stats.todayNewUsers }}</div><div class="stat-lbl">今日新增用户</div></div>
        </div>
        <div class="stat-card">
          <div class="stat-icon" style="background:#f5f3ff;color:#8b5cf6">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 3v18h18"/><path d="M18.7 8l-5.1 5.2-2.8-2.7L7 14.3"/></svg>
          </div>
          <div class="stat-body"><div class="stat-num">{{ stats.totalVisitors }}</div><div class="stat-lbl">累计访客数（去重IP）</div></div>
        </div>
      </div>

      <div class="card" v-if="stats.hourlyStats.length">
        <h3 class="card-title">今日每小时访问量</h3>
        <div class="chart">
          <div v-for="item in stats.hourlyStats" :key="item.hour" class="bar">
            <div class="bar-lbl">{{ item.hour }}时</div>
            <div class="bar-trk"><div class="bar-fill" :style="{width:getBarWidth(item.count)}"></div></div>
            <div class="bar-val">{{ item.count }}</div>
          </div>
        </div>
      </div>

      <div class="card" v-if="stats.topIps.length">
        <h3 class="card-title">今日热门IP TOP10</h3>
        <div class="ips">
          <div v-for="(item, idx) in stats.topIps" :key="item.ip" class="ip">
            <span class="ip-rk">{{ idx + 1 }}</span>
            <span class="ip-ad">{{ item.ip }}</span>
            <span class="ip-ct">{{ item.count }}次</span>
          </div>
        </div>
      </div>

      <div class="card">
        <h3 class="card-title">访客记录列表</h3>
        <div class="table-wrap">
          <table class="table">
            <thead><tr><th style="width:56px">ID</th><th style="width:130px">IP地址</th><th style="width:80px">用户</th><th>访问路径</th><th>User-Agent</th><th style="width:150px">访问时间</th></tr></thead>
            <tbody v-if="!listLoading">
              <tr v-for="item in visitorList" :key="item.id">
                <td class="td-mono">{{ item.id }}</td>
                <td>{{ item.ip }}</td>
                <td>{{ item.username || '游客' }}</td>
                <td class="td-ellipsis">{{ item.url }}</td>
                <td class="td-ellipsis ua">{{ item.user_agent }}</td>
                <td class="td-time">{{ item.created_at.replace('T', ' ').slice(0, 19) }}</td>
              </tr>
            </tbody>
          </table>
          <div v-if="listLoading" class="empty">加载中...</div>
        </div>
        <div v-if="total > pageSize" class="pager-bar">
          <span class="pager-info">共 {{ total }} 条，第 {{ page }} / {{ Math.ceil(total / pageSize) }} 页</span>
          <div class="pager-btns">
            <button :disabled="page <= 1" @click="onPageChange(page - 1)">
              <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="15 18 9 12 15 6"/></svg>
            </button>
            <span class="pg-num">{{ page }}</span>
            <button :disabled="page >= Math.ceil(total / pageSize)" @click="onPageChange(page + 1)">
              <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="9 18 15 12 9 6"/></svg>
            </button>
          </div>
        </div>
      </div>
    </template>
  </div>
</template>

<style scoped>
.page { min-width: 0; }
.page-bar { display: flex; align-items: center; justify-content: space-between; margin-bottom: 20px; }
.page-title { font-size: 22px; font-weight: 700; color: #1a1a1a; margin: 0; letter-spacing: -.3px; }
.date-pick { position: relative; display: flex; align-items: center; cursor: pointer; }
.date-inp { width: 150px; height: 36px; padding: 0 36px 0 12px; border: 1px solid #e5e5e5; border-radius: 10px; font-size: 13px; color: #333; cursor: pointer; background: #fff; appearance: none; -webkit-appearance: none; }
.date-inp::-webkit-calendar-picker-indicator { display: none; }
.date-inp:focus { outline: none; border-color: #aaa; }
.date-pick svg { position: absolute; right: 10px; top: 50%; transform: translateY(-50%); color: #bbb; pointer-events: none; }

.stats-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(240px, 1fr)); gap: 16px; margin-bottom: 20px; }
.stat-card { background: #fff; border-radius: 14px; padding: 22px 20px; display: flex; align-items: center; gap: 16px; box-shadow: 0 1px 3px rgba(0,0,0,.04); }
.stat-icon { width: 46px; height: 46px; border-radius: 12px; display: flex; align-items: center; justify-content: center; flex-shrink: 0; }
.stat-num { font-size: 26px; font-weight: 800; color: #1a1a1a; line-height: 1; letter-spacing: -.5px; }
.stat-lbl { font-size: 13px; color: #999; margin-top: 4px; }

.card { background: #fff; border-radius: 14px; padding: 20px; margin-bottom: 16px; box-shadow: 0 1px 3px rgba(0,0,0,.04); }
.card-title { font-size: 15px; font-weight: 700; color: #1a1a1a; margin: 0 0 16px; }

.chart { display: flex; flex-direction: column; gap: 8px; }
.bar { display: flex; align-items: center; gap: 12px; }
.bar-lbl { width: 44px; font-size: 12px; color: #888; text-align: right; }
.bar-trk { flex: 1; height: 22px; background: #f5f5f5; border-radius: 5px; overflow: hidden; }
.bar-fill { height: 100%; background: #ddd; border-radius: 5px; transition: width .3s; min-width: 2px; }
.bar-val { width: 44px; font-size: 12px; font-weight: 600; color: #333; }

.ips { display: flex; flex-direction: column; gap: 6px; }
.ip { display: flex; align-items: center; gap: 12px; padding: 8px 12px; background: #fafafa; border-radius: 10px; }
.ip-rk { width: 24px; height: 24px; border-radius: 50%; background: #555; color: #fff; display: flex; align-items: center; justify-content: center; font-size: 11px; font-weight: 600; flex-shrink: 0; }
.ip-ad { flex: 1; font-family: 'SF Mono', 'Cascadia Code', monospace; font-size: 13px; color: #333; }
.ip-ct { font-size: 13px; color: #999; }

.table-wrap { overflow-x: auto; }
.table { width: 100%; border-collapse: collapse; font-size: 13px; }
.table th { padding: 11px 14px; text-align: left; font-size: 11px; font-weight: 600; color: #999; text-transform: uppercase; letter-spacing: .5px; background: #fafafa; border-bottom: 1px solid #f0f0f0; white-space: nowrap; }
.table td { padding: 11px 14px; border-bottom: 1px solid #f5f5f5; color: #444; }
.table tbody tr:hover { background: #fafafa; }
.td-mono { font-family: 'SF Mono', 'Cascadia Code', monospace; font-size: 12px; color: #999; }
.td-ellipsis { max-width: 200px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.ua { color: #888; max-width: 220px; }
.td-time { white-space: nowrap; color: #999; font-size: 12px; }

.pager-bar { margin-top: 16px; display: flex; justify-content: space-between; align-items: center; }
.pager-info { font-size: 12px; color: #999; }
.pager-btns { display: flex; align-items: center; gap: 10px; }
.pager-btns button { width: 34px; height: 34px; display: flex; align-items: center; justify-content: center; border: 1px solid #e5e5e5; border-radius: 8px; background: #fff; cursor: pointer; color: #555; }
.pager-btns button:hover:not(:disabled) { border-color: #aaa; }
.pager-btns button:disabled { opacity: .4; cursor: not-allowed; }
.pg-num { font-size: 13px; font-weight: 600; color: #333; min-width: 24px; text-align: center; }
.empty { padding: 40px; text-align: center; color: #bbb; }
.loading { display: flex; justify-content: center; padding: 60px 0; }
.spinner { width: 30px; height: 30px; border: 3px solid #eee; border-top-color: #bbb; border-radius: 50%; animation: spin .6s linear infinite; }
@keyframes spin { to { transform: rotate(360deg); } }
</style>