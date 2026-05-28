<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { showToast, showSuccessToast } from 'vant'
import { submitFeedback } from '@/api/userFeedback'

const router = useRouter()

const feedbackType = ref('suggestion')
const content = ref('')
const contact = ref('')
const submitting = ref(false)

const types = [
  { value: 'suggestion', label: '功能建议' },
  { value: 'bug', label: '问题反馈' },
  { value: 'content', label: '内容举报' },
  { value: 'other', label: '其他' },
]

async function handleSubmit() {
  if (!content.value.trim()) {
    showToast('请输入反馈内容')
    return
  }
  if (content.value.trim().length < 10) {
    showToast('反馈内容至少10个字')
    return
  }

  submitting.value = true
  try {
    const res = await submitFeedback({
      type: feedbackType.value,
      content: content.value.trim(),
      contact: contact.value.trim(),
    })
    if (res.code === 0) {
      showSuccessToast('感谢您的反馈')
      setTimeout(() => router.back(), 1000)
    } else {
      showToast(res.message || '提交失败')
    }
  } catch {
    showToast('提交失败，请重试')
  } finally {
    submitting.value = false
  }
}
</script>

<template>
  <div class="feedback-page">
    <div class="content">
      <div class="section">
        <div class="section-title">反馈类型</div>
        <div class="type-list">
          <div
            v-for="type in types"
            :key="type.value"
            class="type-item"
            :class="{ active: feedbackType === type.value }"
            @click="feedbackType = type.value"
          >
            {{ type.label }}
          </div>
        </div>
      </div>

      <div class="section">
        <div class="section-title">反馈内容</div>
        <textarea
          v-model="content"
          class="textarea"
          placeholder="请详细描述您的问题或建议（至少10个字）"
          rows="6"
          maxlength="500"
        ></textarea>
        <div class="word-count">{{ content.length }}/500</div>
      </div>

      <div class="section">
        <div class="section-title">联系方式 <span class="optional">(选填)</span></div>
        <input
          v-model="contact"
          class="input"
          placeholder="手机号或邮箱，方便我们联系您"
        />
      </div>

      <button class="submit-btn" :disabled="submitting" @click="handleSubmit">
        {{ submitting ? '提交中...' : '提交反馈' }}
      </button>
    </div>
  </div>
</template>

<style scoped>
.feedback-page {
  min-height: 100vh;
  background: #f5f5f5;
}

.content {
  padding: 16px;
}

.section {
  margin-bottom: 20px;
}

.section-title {
  font-size: 14px;
  font-weight: 500;
  color: #333;
  margin-bottom: 10px;
}

.optional {
  font-size: 12px;
  color: #999;
  font-weight: 400;
}

.type-list {
  display: flex;
  flex-wrap: wrap;
  gap: 10px;
}

.type-item {
  padding: 8px 16px;
  background: #fff;
  border: 1px solid #e8e8e8;
  border-radius: 8px;
  font-size: 14px;
  color: #666;
  cursor: pointer;
  transition: all 0.2s;
}

.type-item.active {
  background: #1a1a1a;
  border-color: #1a1a1a;
  color: #fff;
}

.textarea {
  width: 100%;
  padding: 12px;
  border: 1px solid #e8e8e8;
  border-radius: 10px;
  font-size: 14px;
  color: #333;
  background: #fff;
  outline: none;
  resize: none;
  box-sizing: border-box;
  font-family: inherit;
}

.textarea:focus {
  border-color: #1a1a1a;
}

.word-count {
  text-align: right;
  font-size: 12px;
  color: #999;
  margin-top: 6px;
}

.input {
  width: 100%;
  padding: 12px;
  border: 1px solid #e8e8e8;
  border-radius: 10px;
  font-size: 14px;
  color: #333;
  background: #fff;
  outline: none;
  box-sizing: border-box;
}

.input:focus {
  border-color: #1a1a1a;
}

.submit-btn {
  width: 100%;
  height: 48px;
  background: #10B981;
  color: #fff;
  border: none;
  border-radius: 10px;
  font-size: 16px;
  font-weight: 500;
  cursor: pointer;
  margin-top: 10px;
}

.submit-btn:disabled {
  opacity: 0.5;
}

@media (min-width: 768px) {
  .feedback-page {
    background: transparent;
    max-width: 700px;
    margin: 0 auto;
    padding: 0;
  }
}
</style>
