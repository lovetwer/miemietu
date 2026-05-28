<template>
  <div class="checkin-page">
    <div class="checkin-card">
      <h2>每日签到</h2>

      <div class="stats">
        <div class="stat-item">
          <span class="stat-value">{{ status.points }}</span>
          <span class="stat-label">当前积分</span>
        </div>
        <div class="stat-item">
          <span class="stat-value">{{ status.streak }}</span>
          <span class="stat-label">连续签到</span>
        </div>
        <div class="stat-item">
          <span class="stat-value">{{ status.total }}</span>
          <span class="stat-label">总签到天数</span>
        </div>
      </div>

      <button
        class="checkin-btn"
        :class="{ disabled: status.checkedIn }"
        @click="handleCheckin"
        :disabled="status.checkedIn"
      >
        {{ status.checkedIn ? '今日已签到' : '立即签到' }}
      </button>

      <CheckinSuccessModal
        v-model:show="showSuccessModal"
        :points="checkinResult?.pointsEarned"
        :streak="checkinResult?.streak"
        :total-points="checkinResult?.totalPoints"
      />

      <!-- 日历 -->
      <div class="calendar">
        <div class="calendar-header">
          <button class="nav-btn" @click="prevMonth">&lt;</button>
          <span class="calendar-title">{{ calendarYear }}年{{ calendarMonth }}月</span>
          <button class="nav-btn" @click="nextMonth">&gt;</button>
        </div>
        <div class="calendar-weekdays">
          <span v-for="w in weekdays" :key="w" class="weekday">{{ w }}</span>
        </div>
        <div class="calendar-grid">
          <div
            v-for="(cell, idx) in calendarCells"
            :key="idx"
            class="calendar-cell"
            :class="{
              empty: !cell.day,
              checked: cell.checked,
              today: cell.isToday,
            }"
          >
            <span v-if="cell.day" class="day-num">{{ cell.day }}</span>
            <span v-if="cell.checked" class="check-dot"></span>
          </div>
        </div>
        <div class="calendar-legend">
          <span class="legend-item"><span class="legend-dot dot-checked"></span>已签到</span>
          <span class="legend-item"><span class="legend-dot dot-today"></span>今天</span>
        </div>
      </div>

      <div class="rules">
        <h3>签到规则</h3>
        <ul>
          <li>每日签到可获得 <strong>1积分</strong></li>
          <li>连续签到30天以上，每次签到额外获得 <strong>30积分</strong></li>
          <li>连续签到365天，一次性获得 <strong>300积分</strong> 奖励</li>
        </ul>
      </div>

      <div class="redeem-entry" @click="goRedeem">
        <div class="redeem-left">
          <div class="redeem-icon-wrap">
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M20.59 13.41l-7.17 7.17a2 2 0 0 1-2.83 0L2 12V2h10l8.59 8.59a2 2 0 0 1 0 2.82z"/><line x1="7" y1="7" x2="7.01" y2="7"/></svg>
          </div>
          <div class="redeem-info">
            <span class="redeem-title">积分兑换</span>
            <span class="redeem-desc">1000积分 = 1元红包</span>
          </div>
        </div>
        <div class="redeem-arrow">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><polyline points="9 18 15 12 9 6"/></svg>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, watch } from 'vue'
import { useRouter } from 'vue-router'
import { getCheckinStatus, checkin, CheckinStatus, CheckinResult, getCheckinCalendar } from '@/api/checkin'
import CheckinSuccessModal from '@/components/CheckinSuccessModal.vue'

const router = useRouter()

const weekdays = ['一', '二', '三', '四', '五', '六', '日']

const status = ref<CheckinStatus>({
  checkedIn: false,
  streak: 0,
  total: 0,
  points: 0,
})

const checkinResult = ref<CheckinResult | null>(null)
const showSuccessModal = ref(false)
const loading = ref(false)

const today = new Date()
const calendarYear = ref(today.getFullYear())
const calendarMonth = ref(today.getMonth() + 1)
const checkedDates = ref<string[]>([])
const calendarCells = ref<any[]>([])

interface CalendarCell {
  day: number | null
  dateStr: string
  checked: boolean
  isToday: boolean
}

const buildCalendar = () => {
  const year = calendarYear.value
  const month = calendarMonth.value
  const firstDay = new Date(year, month - 1, 1)
  const lastDay = new Date(year, month, 0).getDate()
  const monthStr = `${year}-${String(month).padStart(2, '0')}`

  let startWeekday = firstDay.getDay()
  startWeekday = startWeekday === 0 ? 6 : startWeekday - 1

  const cells: CalendarCell[] = []

  for (let i = 0; i < startWeekday; i++) {
    cells.push({ day: null, dateStr: '', checked: false, isToday: false })
  }

  const checkedSet = new Set(checkedDates.value)
  for (let d = 1; d <= lastDay; d++) {
    const dateStr = `${monthStr}-${String(d).padStart(2, '0')}`
    const isChecked = checkedSet.has(dateStr)
    const isToday =
      year === today.getFullYear() &&
      month === today.getMonth() + 1 &&
      d === today.getDate()
    cells.push({ day: d, dateStr, checked: isChecked, isToday })
  }

  calendarCells.value = cells
}

const loadStatus = async () => {
  try {
    const res = await getCheckinStatus()
    if (res.code === 0 && res.data) {
      status.value = res.data
    }
  } catch (error) {
    console.error('Failed to load check-in status:', error)
  }
}

const loadCalendar = async () => {
  try {
    const res = await getCheckinCalendar(calendarYear.value, calendarMonth.value)
    console.log('日历API返回：', res)
    if (res.code === 0 && res.data) {
      checkedDates.value = res.data.checkedDates || []
      console.log('签到日期：', checkedDates.value)
    }
  } catch (error) {
    console.error('加载日历失败：', error)
  } finally {
    buildCalendar()
    console.log('calendarCells：', calendarCells.value.filter(c => c.checked))
  }
}

const prevMonth = () => {
  if (calendarMonth.value === 1) {
    calendarMonth.value = 12
    calendarYear.value--
  } else {
    calendarMonth.value--
  }
}

const nextMonth = () => {
  if (calendarMonth.value === 12) {
    calendarMonth.value = 1
    calendarYear.value++
  } else {
    calendarMonth.value++
  }
}

watch([calendarYear, calendarMonth], () => {
  checkedDates.value = []
  buildCalendar()
  loadCalendar()
})

const handleCheckin = async () => {
  if (status.value.checkedIn || loading.value) return

  loading.value = true
  try {
    const res = await checkin()
    if (res.code === 0 && res.data) {
      checkinResult.value = res.data
      status.value.checkedIn = true
      status.value.streak = res.data.streak
      status.value.points = res.data.totalPoints
      status.value.total += 1
      const todayStr = today.toISOString().slice(0, 10)
      if (!checkedDates.value.includes(todayStr)) {
        checkedDates.value.push(todayStr)
      }
      buildCalendar()
      showSuccessModal.value = true
    } else {
      alert(res.message || '签到失败')
    }
  } catch (error: any) {
    alert(error.message || '签到失败')
  } finally {
    loading.value = false
  }
}

onMounted(() => {
  loadStatus()
  buildCalendar()
  loadCalendar()
})

function goRedeem() {
  router.push('/redeem')
}
</script>

<style scoped>
.checkin-page {
  max-width: 600px;
  margin: 0 auto;
  padding: 20px;
}

.checkin-card {
  background: white;
  border-radius: 16px;
  padding: 32px 28px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.08);
  text-align: center;
}

.checkin-card h2 {
  margin-bottom: 28px;
  color: #1a1a1a;
  font-size: 24px;
}

.stats {
  display: flex;
  justify-content: space-around;
  margin-bottom: 28px;
  padding: 0 10px;
}

.stat-item {
  display: flex;
  flex-direction: column;
  align-items: center;
}

.stat-value {
  font-size: 32px;
  font-weight: bold;
  color: #1a1a1a;
  line-height: 1;
}

.stat-label {
  font-size: 13px;
  color: #999;
  margin-top: 6px;
}

.checkin-btn {
  width: 200px;
  height: 48px;
  border: none;
  border-radius: 24px;
  background: linear-gradient(135deg, #1a1a1a, #444);
  color: white;
  font-size: 17px;
  font-weight: bold;
  cursor: pointer;
  transition: all 0.3s;
  margin-bottom: 20px;
  letter-spacing: 2px;
}

.checkin-btn:hover:not(.disabled) {
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(26, 26, 26, 0.3);
}

.checkin-btn.disabled {
  background: #d0d0d0;
  cursor: not-allowed;
  color: #fff;
}

.checkin-result {
  background: linear-gradient(135deg, #f0f9ff, #e6f7ff);
  border-radius: 10px;
  padding: 16px 20px;
  margin-bottom: 24px;
  text-align: left;
  border-left: 4px solid #1a1a1a;
}

.result-title {
  font-size: 16px;
  font-weight: bold;
  color: #1a1a1a;
  margin-bottom: 8px !important;
}

.checkin-result p {
  margin: 6px 0;
  color: #333;
  font-size: 14px;
}

.bonus {
  color: #ff6b35 !important;
  font-weight: bold;
}

/* 日历样式 */
.calendar {
  margin: 24px 0;
}

.calendar-header {
  display: flex;
  justify-content: center;
  align-items: center;
  gap: 24px;
  margin-bottom: 18px;
}

.calendar-title {
  font-size: 18px;
  font-weight: bold;
  color: #1a1a1a;
  min-width: 120px;
}

.nav-btn {
  width: 34px;
  height: 34px;
  border: 1px solid #e0e0e0;
  border-radius: 50%;
  background: white;
  cursor: pointer;
  font-size: 15px;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: all 0.2s;
  color: #666;
}

.nav-btn:hover {
  background: #1a1a1a;
  color: white;
  border-color: #1a1a1a;
}

.calendar-weekdays {
  display: grid;
  grid-template-columns: repeat(7, 1fr);
  gap: 4px;
  margin-bottom: 8px;
}

.weekday {
  font-size: 12px;
  color: #bbb;
  padding: 8px 0;
  font-weight: 500;
}

.calendar-grid {
  display: grid;
  grid-template-columns: repeat(7, 1fr);
  gap: 4px;
}

.calendar-cell {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  height: 48px;
  border-radius: 12px;
  font-size: 14px;
  color: #333;
  transition: all 0.2s;
  position: relative;
}

.calendar-cell.empty {
  visibility: hidden;
}

.day-num {
  line-height: 1;
}

/* 已签到：白色底色 + 下方绿色小圆点 */
.calendar-cell.checked {
  background: #f0faf0;
  border: 1px solid #d0e8d0;
}

.check-dot {
  width: 6px;
  height: 6px;
  border-radius: 50%;
  background: #52c41a;
  margin-top: 3px;
}

/* 今天：橙色背景高亮 */
.calendar-cell.today {
  background: #fff3e0;
  font-weight: bold;
}

/* 今天且已签到 */
.calendar-cell.checked.today {
  background: #e6ffe6;
  border: 1.5px solid #52c41a;
}

/* 图例 */
.calendar-legend {
  display: flex;
  justify-content: center;
  gap: 24px;
  margin-top: 14px;
  font-size: 12px;
  color: #999;
}

.legend-item {
  display: flex;
  align-items: center;
  gap: 5px;
}

.legend-dot {
  width: 10px;
  height: 10px;
  border-radius: 50%;
  display: inline-block;
}

.dot-checked {
  background: #52c41a;
}

.dot-today {
  border: 2px solid #ff6b35;
  background: transparent;
}

.rules {
  text-align: left;
  margin-top: 28px;
  padding-top: 20px;
  border-top: 1px solid #f0f0f0;
}

.rules h3 {
  color: #333;
  margin-bottom: 10px;
  font-size: 15px;
}

.rules ul {
  list-style: none;
  padding: 0;
}

.rules li {
  padding: 4px 0;
  color: #888;
  font-size: 13px;
}

.rules li strong {
  color: #1a1a1a;
}

.redeem-entry {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-top: 20px;
  padding: 16px 20px;
  background: linear-gradient(135deg, #e8f5e9, #c8e6c9);
  border-radius: 12px;
  cursor: pointer;
  transition: all 0.2s;
}

.redeem-entry:active {
  transform: scale(0.98);
}

.redeem-left {
  display: flex;
  align-items: center;
  gap: 14px;
}

.redeem-icon-wrap {
  width: 44px;
  height: 44px;
  border-radius: 12px;
  background: rgba(255, 255, 255, 0.8);
  display: flex;
  align-items: center;
  justify-content: center;
  color: #2e7d32;
}

.redeem-info {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.redeem-title {
  font-size: 15px;
  font-weight: 600;
  color: #1b5e20;
}

.redeem-desc {
  font-size: 12px;
  color: #666;
}

.redeem-arrow {
  color: #666;
  display: flex;
  align-items: center;
}

@media (min-width: 768px) {
  .checkin-page {
    background: transparent;
    max-width: 700px;
    margin: 0 auto;
    padding: 0;
  }
}
</style>
