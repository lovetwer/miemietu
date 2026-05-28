<template>
  <div class="redeem-page">
    <div class="redeem-card">
      <h2>积分兑换</h2>

      <div class="points-info">
        <div class="points-display">
          <span class="points-num">{{ currentPoints }}</span>
          <span class="points-label">当前积分</span>
        </div>
        <div class="exchange-rate">
          <span class="rate-text">1000 积分 = 1 元红包</span>
        </div>
      </div>

      <div class="redeem-form">
        <div class="input-group">
          <label>兑换积分</label>
          <div class="input-wrapper">
            <input
              v-model.number="redeemPointsValue"
              type="number"
              placeholder="请输入积分（1000的倍数）"
              :min="1000"
              :step="1000"
            />
            <button class="quick-btn" @click="redeemPointsValue = 1000">1000</button>
            <button class="quick-btn" @click="redeemPointsValue = 5000">5000</button>
            <button class="quick-btn" @click="redeemPointsValue = 10000">10000</button>
          </div>
          <span class="hint" v-if="redeemPointsValue && redeemPointsValue > 0">
            可兑换 <strong>{{ (redeemPointsValue / 1000).toFixed(2) }}</strong> 元红包
          </span>
        </div>

        <button
          class="redeem-btn"
          :class="{ disabled: !canRedeem }"
          :disabled="!canRedeem"
          @click="handleRedeem"
        >
          {{ redeemButtonText }}
        </button>
      </div>

      <div v-if="redeemResult" class="redeem-result">
        <p class="result-title">🎉 兑换成功！</p>
        <p>扣除积分：<strong>{{ redeemResult.redeemedPoints }}</strong></p>
        <p>获得红包：<strong>{{ redeemResult.yuan }}</strong> 元</p>
        <p>剩余积分：<strong>{{ redeemResult.remainingPoints }}</strong></p>
      </div>

      <div class="rules">
        <h3>兑换规则</h3>
        <ul>
          <li>1000 积分可兑换 1 元红包</li>
          <li>兑换积分必须是 1000 的倍数</li>
          <li>兑换后的红包将在 1-3 个工作日内发放</li>
        </ul>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import { getCheckinStatus, redeemPoints as redeemPointsApi } from '@/api/checkin'

interface RedeemResult {
  redeemedPoints: number
  yuan: string
  remainingPoints: number
}

const currentPoints = ref(0)
const redeemPointsValue = ref<number | null>(null)
const loading = ref(false)
const redeemResult = ref<RedeemResult | null>(null)

const canRedeem = computed(() => {
  if (!redeemPointsValue.value || redeemPointsValue.value <= 0) return false
  if (redeemPointsValue.value % 1000 !== 0) return false
  if (redeemPointsValue.value > currentPoints.value) return false
  return true
})

const redeemButtonText = computed(() => {
  if (!redeemPointsValue.value || redeemPointsValue.value <= 0) return '请输入兑换积分'
  if (redeemPointsValue.value % 1000 !== 0) return '积分必须是1000的倍数'
  if (redeemPointsValue.value > currentPoints.value) return '积分不足'
  return `兑换 ${(redeemPointsValue.value / 1000).toFixed(2)} 元红包`
})

const loadPoints = async () => {
  try {
    const res = await getCheckinStatus()
    if (res.code === 0 && res.data) {
      currentPoints.value = (res.data as any).points || 0
    }
  } catch (error) {
    console.error('Failed to load points:', error)
  }
}

const handleRedeem = async () => {
  if (!canRedeem.value || loading.value) return

  loading.value = true
  redeemResult.value = null

  try {
    const res = await redeemPointsApi(redeemPointsValue.value!)
    if (res.code === 0 && res.data) {
      redeemResult.value = res.data as any
      currentPoints.value = (res.data as any).remainingPoints
      redeemPointsValue.value = null
      alert('兑换成功！')
    } else {
      alert(res.message || '兑换失败')
    }
  } catch (error: any) {
    alert(error.message || '兑换失败')
  } finally {
    loading.value = false
  }
}

onMounted(() => {
  loadPoints()
})
</script>

<style scoped>
.redeem-page {
  max-width: 600px;
  margin: 0 auto;
  padding: 20px;
}

.redeem-card {
  background: white;
  border-radius: 16px;
  padding: 32px 28px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.08);
}

.redeem-card h2 {
  margin-bottom: 28px;
  color: #1a1a1a;
  font-size: 24px;
  text-align: center;
}

.points-info {
  background: linear-gradient(135deg, #1a1a1a, #444);
  border-radius: 12px;
  padding: 24px;
  margin-bottom: 28px;
  text-align: center;
  color: white;
}

.points-display {
  display: flex;
  flex-direction: column;
  align-items: center;
  margin-bottom: 12px;
}

.points-num {
  font-size: 48px;
  font-weight: bold;
  line-height: 1;
}

.points-label {
  font-size: 14px;
  opacity: 0.8;
  margin-top: 8px;
}

.exchange-rate {
  background: rgba(255, 255, 255, 0.15);
  border-radius: 20px;
  padding: 8px 16px;
  display: inline-block;
}

.rate-text {
  font-size: 14px;
  font-weight: 500;
}

.redeem-form {
  margin-bottom: 28px;
}

.input-group {
  margin-bottom: 20px;
}

.input-group label {
  display: block;
  font-size: 14px;
  color: #666;
  margin-bottom: 8px;
  font-weight: 500;
}

.input-wrapper {
  display: flex;
  gap: 8px;
  align-items: center;
}

.input-wrapper input {
  flex: 1;
  height: 44px;
  border: 1.5px solid #e0e0e0;
  border-radius: 8px;
  padding: 0 12px;
  font-size: 14px;
  transition: border-color 0.2s;
}

.input-wrapper input:focus {
  outline: none;
  border-color: #1a1a1a;
}

.quick-btn {
  height: 44px;
  padding: 0 16px;
  border: 1.5px solid #e0e0e0;
  border-radius: 8px;
  background: white;
  color: #333;
  font-size: 14px;
  cursor: pointer;
  transition: all 0.2s;
  white-space: nowrap;
}

.quick-btn:hover {
  background: #1a1a1a;
  color: white;
  border-color: #1a1a1a;
}

.hint {
  display: block;
  font-size: 13px;
  color: #52c41a;
  margin-top: 8px;
}

.hint strong {
  font-size: 16px;
}

.redeem-btn {
  width: 100%;
  height: 48px;
  border: none;
  border-radius: 24px;
  background: linear-gradient(135deg, #1a1a1a, #444);
  color: white;
  font-size: 17px;
  font-weight: bold;
  cursor: pointer;
  transition: all 0.3s;
  letter-spacing: 2px;
}

.redeem-btn:hover:not(.disabled) {
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(26, 26, 26, 0.3);
}

.redeem-btn.disabled {
  background: #d0d0d0;
  cursor: not-allowed;
  color: #fff;
}

.redeem-result {
  background: linear-gradient(135deg, #f0f9ff, #e6f7ff);
  border-radius: 10px;
  padding: 16px 20px;
  margin-bottom: 24px;
  border-left: 4px solid #52c41a;
}

.result-title {
  font-size: 16px;
  font-weight: bold;
  color: #1a1a1a;
  margin-bottom: 12px !important;
}

.redeem-result p {
  margin: 8px 0;
  color: #333;
  font-size: 14px;
}

.redeem-result strong {
  color: #52c41a;
  font-size: 16px;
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
  padding: 6px 0;
  color: #888;
  font-size: 13px;
  padding-left: 20px;
  position: relative;
}

.rules li::before {
  content: "•";
  color: #1a1a1a;
  font-weight: bold;
  position: absolute;
  left: 0;
}

@media (min-width: 768px) {
  .redeem-page {
    background: transparent;
    max-width: 700px;
    margin: 0 auto;
    padding: 0;
  }
}
</style>
