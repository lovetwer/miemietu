<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { getDashboard } from '@/api/admin'
import type { DashboardData } from '@/types'

const data = ref<DashboardData | null>(null)
const loading = ref(true)

async function loadData() {
  loading.value = true
  try {
    const res = await getDashboard()
    if (res.code === 0) {
      data.value = res.data
    }
  } finally {
    loading.value = false
  }
}

onMounted(loadData)
</script>

<template>
  <div class="dashboard">
    <div class="page-bar">
      <h1 class="page-title">数据概览</h1>
      <span class="page-sub">实时数据统计</span>
    </div>

    <div v-if="loading" class="loading">
      <div class="spinner"></div>
    </div>

    <div v-else-if="data" class="stats-grid">
      <div class="stat-card">
        <div class="card-icon" style="background: #f0f4ff; color: #4f6ef7;">
          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M17.5 19H9a7 7 0 1 1 6.71-9h1.79a4.5 4.5 0 1 1 0 9Z"/>
          </svg>
        </div>
        <div class="card-body">
          <div class="card-num">{{ data.today_yangmao }}</div>
          <div class="card-label">今日新增羊毛</div>
        </div>
      </div>

      <div class="stat-card">
        <div class="card-icon" style="background: #fff8ed; color: #f5a623;">
          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/>
          </svg>
        </div>
        <div class="card-body">
          <div class="card-num">{{ data.pending_count }}</div>
          <div class="card-label">待审核数量</div>
        </div>
      </div>

      <div class="stat-card">
        <div class="card-icon" style="background: #ecfdf5; color: #10b981;">
          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M22 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/>
          </svg>
        </div>
        <div class="card-body">
          <div class="card-num">{{ data.total_users }}</div>
          <div class="card-label">总用户数</div>
        </div>
      </div>

      <div class="stat-card">
        <div class="card-icon" style="background: #f5f3ff; color: #8b5cf6;">
          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M2 12s3-7 10-7 10 7 10 7-3 7-10 7-10-7-10-7Z"/><circle cx="12" cy="12" r="3"/>
          </svg>
        </div>
        <div class="card-body">
          <div class="card-num">{{ data.today_views }}</div>
          <div class="card-label">今日浏览量</div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.page-bar {
  display: flex;
  align-items: baseline;
  gap: 12px;
  margin-bottom: 28px;
}

.page-title {
  font-size: 22px;
  font-weight: 700;
  color: #1a1a1a;
  margin: 0;
  letter-spacing: -0.3px;
}

.page-sub {
  font-size: 13px;
  color: #aaa;
}

.stats-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(240px, 1fr));
  gap: 16px;
}

.stat-card {
  background: #fff;
  border-radius: 14px;
  padding: 22px 20px;
  display: flex;
  align-items: center;
  gap: 16px;
  box-shadow: 0 1px 3px rgba(0, 0, 0, 0.04);
  transition: box-shadow 0.2s;
}

.stat-card:hover {
  box-shadow: 0 4px 16px rgba(0, 0, 0, 0.06);
}

.card-icon {
  width: 46px;
  height: 46px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.card-num {
  font-size: 26px;
  font-weight: 800;
  color: #1a1a1a;
  line-height: 1;
  letter-spacing: -0.5px;
}

.card-label {
  font-size: 13px;
  color: #999;
  margin-top: 4px;
}

.loading {
  display: flex;
  justify-content: center;
  padding: 80px 0;
}

.spinner {
  width: 32px;
  height: 32px;
  border: 3px solid #eee;
  border-top-color: #bbb;
  border-radius: 50%;
  animation: spin 0.6s linear infinite;
}

@keyframes spin {
  to { transform: rotate(360deg); }
}
</style>