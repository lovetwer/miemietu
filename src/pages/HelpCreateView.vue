<script setup lang="ts">
import { ref, computed } from 'vue'
import { useRouter } from 'vue-router'
import { showToast, showSuccessToast } from 'vant'
import { useAuthStore } from '@/stores/auth'
import { createMutualHelp } from '@/api/mutualHelps'

const router = useRouter()
const authStore = useAuthStore()

const selectedPlatform = ref('拼多多')
const title = ref('')
const linkUrl = ref('')
const description = ref('')
const rewardPoints = ref('0')
const maxProofs = ref('1')
const submitting = ref(false)

const platforms = ['拼多多', '支付宝', '京东', '美团', '其他']
const currentPoints = computed(() => authStore.user?.points ?? 0)

async function submit() {
  if (!title.value.trim() || !linkUrl.value.trim()) return

  const reward = parseInt(rewardPoints.value) || 0
  if (reward > currentPoints.value) {
    showToast(`积分不足，当前积分: ${currentPoints.value}`)
    return
  }

  submitting.value = true
  try {
    const res = await createMutualHelp({
      platform: selectedPlatform.value,
      title: title.value.trim(),
      link_url: linkUrl.value.trim(),
      description: description.value.trim() || undefined,
      reward_points: reward,
      max_proofs: parseInt(maxProofs.value) || 1,
    })
    if (res.code === 0) {
      showSuccessToast(res.message || '发布成功')
      router.back()
    } else {
      showToast(res.message || '发布失败')
    }
  } catch {
    showToast('网络错误')
  } finally {
    submitting.value = false
  }
}
</script>

<template>
  <div class="create-page">
    <div class="form">
      <div class="field">
        <label>平台</label>
        <div class="platform-selector">
          <span
            v-for="p in platforms"
            :key="p"
            class="platform-chip"
            :class="{ active: selectedPlatform === p }"
            @click="selectedPlatform = p"
          >{{ p }}</span>
        </div>
      </div>

      <div class="field">
        <label>标题</label>
        <input v-model="title" placeholder="例如：拼多多助力一下" />
      </div>

      <div class="field">
        <label>互助链接</label>
        <input v-model="linkUrl" placeholder="粘贴互助链接" />
      </div>

      <div class="field">
        <label>描述（选填）</label>
        <textarea v-model="description" placeholder="补充说明，如需要新用户等" rows="3"></textarea>
      </div>

      <div class="field">
        <label>悬赏积分</label>
        <input v-model="rewardPoints" type="number" placeholder="0 表示免费" min="0" />
        <span class="hint">当前积分: {{ currentPoints }}</span>
      </div>

      <div class="field">
        <label>需要人数</label>
        <input v-model="maxProofs" type="number" placeholder="默认1人" min="1" />
      </div>

      <button class="submit-btn" :disabled="submitting || !title.trim() || !linkUrl.trim()" @click="submit">
        {{ submitting ? '发布中...' : '发布' }}
      </button>
    </div>
  </div>
</template>

<style scoped>
.create-page {
  background: #f5f5f5;
  min-height: 100vh;
}

.form {
  padding: 16px;
}

.field {
  margin-bottom: 16px;
}

.field label {
  display: block;
  font-size: 14px;
  font-weight: 600;
  color: #333;
  margin-bottom: 8px;
}

.field input, .field textarea {
  width: 100%;
  border: 1px solid #e2e8f0;
  border-radius: 10px;
  padding: 14px;
  font-size: 14px;
  background: #fff;
  box-sizing: border-box;
}

.field input:focus, .field textarea:focus {
  outline: none;
  border-color: #55BB8A;
}

.field textarea {
  resize: none;
}

.hint {
  display: block;
  font-size: 12px;
  color: #999;
  margin-top: 6px;
}

.platform-selector {
  display: flex;
  flex-wrap: wrap;
  gap: 10px;
}

.platform-chip {
  padding: 10px 20px;
  border: 1px solid #e2e8f0;
  border-radius: 8px;
  font-size: 14px;
  color: #333;
  background: #fff;
  cursor: pointer;
  transition: all 0.2s;
}

.platform-chip.active {
  background: #55BB8A;
  color: #fff;
  border-color: #55BB8A;
  font-weight: 600;
}

.submit-btn {
  width: 100%;
  padding: 14px;
  background: #55BB8A;
  color: #fff;
  border: none;
  border-radius: 10px;
  font-size: 16px;
  font-weight: 600;
  cursor: pointer;
  margin-top: 10px;
}

.submit-btn:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

@media (min-width: 768px) {
  .create-page {
    max-width: 500px;
    margin: 0 auto;
    background: transparent;
  }
}
</style>
