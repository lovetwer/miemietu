<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import { deviceLogin } from '@/api/auth'
import { getDeviceInfo } from '@/utils/device'
import { showToast, showSuccessToast } from 'vant'

const router = useRouter()
const authStore = useAuthStore()
const loading = ref(false)
const showCredentials = ref(false)
const credentials = ref({ username: '', password: '' })

async function handleOneClickLogin() {
  loading.value = true
  try {
    const deviceInfo = getDeviceInfo()
    const res = await deviceLogin(deviceInfo)

    if (res.code === 0 && res.data) {
      authStore.token = res.data.token
      authStore.user = res.data.user
      localStorage.setItem('token', res.data.token)

      if (res.data.isNew && res.data.credentials) {
        credentials.value = res.data.credentials
        showCredentials.value = true
      } else {
        showSuccessToast('登录成功')
        router.push('/')
      }
    } else {
      showToast(res.message || '登录失败')
    }
  } catch {
    showToast('网络错误，请重试')
  } finally {
    loading.value = false
  }
}

function handleCopy(text: string) {
  try {
    if (navigator.clipboard && typeof navigator.clipboard.writeText === 'function') {
      navigator.clipboard.writeText(text)
    } else {
      const input = document.createElement('input')
      input.value = text
      document.body.appendChild(input)
      input.select()
      document.execCommand('copy')
      document.body.removeChild(input)
    }
  } catch {
    const input = document.createElement('input')
    input.value = text
    document.body.appendChild(input)
    input.select()
    document.execCommand('copy')
    document.body.removeChild(input)
  }
  showSuccessToast('已复制')
}

function handleConfirm() {
  showCredentials.value = false
  showSuccessToast('请妥善保管账号密码')
  router.push('/')
}
</script>

<template>
  <div class="one-click-login">
    <button class="one-click-btn" :disabled="loading" @click="handleOneClickLogin">
      <svg v-if="!loading" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
        <path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4"/>
        <polyline points="10 17 15 12 10 7"/>
        <line x1="15" y1="12" x2="3" y2="12"/>
      </svg>
      <svg v-else class="spin" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
        <path d="M21 12a9 9 0 1 1-6.219-8.56"/>
      </svg>
      {{ loading ? '登录中...' : '一键登录' }}
    </button>

    <!-- 账号密码弹窗 -->
    <div v-if="showCredentials" class="credentials-mask">
      <div class="credentials-dialog">
        <h3>注册成功</h3>
        <p class="tip">请保存您的账号密码，可用于其他方式登录</p>

        <div class="credential-item">
          <label>账号</label>
          <div class="credential-value">
            <span>{{ credentials.username }}</span>
            <button class="copy-btn" @click="handleCopy(credentials.username)">复制</button>
          </div>
        </div>

        <div class="credential-item">
          <label>密码</label>
          <div class="credential-value">
            <span>{{ credentials.password }}</span>
            <button class="copy-btn" @click="handleCopy(credentials.password)">复制</button>
          </div>
        </div>

        <button class="confirm-btn" @click="handleConfirm">我已保存，进入首页</button>
      </div>
    </div>
  </div>
</template>

<style scoped>
.one-click-login {
  margin-top: 16px;
}

.one-click-btn {
  width: 100%;
  height: 48px;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  background: linear-gradient(135deg, #10B981, #34D399);
  color: #fff;
  border: none;
  border-radius: 12px;
  font-size: 16px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.2s;
}

.one-click-btn:hover:not(:disabled) {
  background: linear-gradient(135deg, #34D399, #6EE7B7);
}

.one-click-btn:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}

.one-click-btn:active:not(:disabled) {
  transform: scale(0.98);
}

.spin {
  animation: spin 0.7s linear infinite;
}

@keyframes spin {
  to { transform: rotate(360deg); }
}

.credentials-mask {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0, 0, 0, 0.5);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 2000;
  padding: 24px;
}

.credentials-dialog {
  background: #fff;
  border-radius: 16px;
  padding: 28px 24px;
  width: 100%;
  max-width: 360px;
}

.credentials-dialog h3 {
  font-size: 20px;
  font-weight: 700;
  color: #1a1a1a;
  margin: 0 0 8px;
  text-align: center;
}

.tip {
  font-size: 13px;
  color: #999;
  text-align: center;
  margin: 0 0 20px;
}

.credential-item {
  margin-bottom: 16px;
}

.credential-item label {
  display: block;
  font-size: 13px;
  color: #666;
  margin-bottom: 6px;
}

.credential-value {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 12px 14px;
  background: #f5f5f5;
  border-radius: 10px;
}

.credential-value span {
  font-size: 15px;
  font-weight: 600;
  color: #1a1a1a;
  font-family: monospace;
}

.copy-btn {
  padding: 4px 12px;
  background: #1a1a1a;
  color: #fff;
  border: none;
  border-radius: 6px;
  font-size: 12px;
  cursor: pointer;
}

.copy-btn:active {
  background: #333;
}

.confirm-btn {
  width: 100%;
  height: 48px;
  background: #1a1a1a;
  color: #fff;
  border: none;
  border-radius: 12px;
  font-size: 15px;
  font-weight: 600;
  cursor: pointer;
  margin-top: 8px;
}

.confirm-btn:active {
  background: #333;
}
</style>
