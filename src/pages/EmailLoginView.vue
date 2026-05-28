<script setup lang="ts">
import { ref } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useAuthStore } from '@/stores/auth'

const router = useRouter()
const route = useRoute()
const authStore = useAuthStore()
const email = ref('')
const password = ref('')
const loading = ref(false)
const errorMsg = ref('')

const randomStr = Math.random().toString(36).slice(2, 8)

async function handleLogin() {
  errorMsg.value = ''
  if (!email.value.trim()) { errorMsg.value = '请输入邮箱'; return }
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.value.trim())) { errorMsg.value = '请输入有效的邮箱地址'; return }
  if (!password.value) { errorMsg.value = '请输入密码'; return }

  loading.value = true
  try {
    const res = await authStore.login(email.value.trim(), password.value)
    if (res.code === 0) {
      const redirect = (route.query.redirect as string) || '/'
      router.push(redirect)
    } else {
      errorMsg.value = res.message
    }
  } catch {
    errorMsg.value = '网络错误，请重试'
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <div class="login-page">
    <!-- 返回按钮 -->
    <button class="back-btn" @click="router.back()">
      <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
        <path d="M15 18l-6-6 6-6"/>
      </svg>
    </button>

    <div class="login-content">
      <div class="login-card">
        <h1 class="login-title">邮箱登录</h1>
        <p class="login-subtitle">请输入你的邮箱和密码</p>

        <div v-if="errorMsg" class="error-banner">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#DC2626" stroke-width="2">
            <circle cx="12" cy="12" r="10"/>
            <line x1="12" y1="8" x2="12" y2="12"/>
            <line x1="12" y1="16" x2="12.01" y2="16"/>
          </svg>
          <span>{{ errorMsg }}</span>
        </div>

        <div class="form-group">
          <label class="form-label">邮箱</label>
          <input
            v-model="email"
            type="email"
            placeholder="请输入邮箱"
            :autocomplete="'off-' + randomStr"
            :name="'email-' + randomStr"
            @keyup.enter="handleLogin"
          />
        </div>

        <div class="form-group">
          <label class="form-label">密码</label>
          <input
            v-model="password"
            type="password"
            placeholder="请输入密码"
            :autocomplete="'new-password-' + randomStr"
            :name="'password-' + randomStr"
            @keyup.enter="handleLogin"
          />
        </div>

        <button class="login-btn" :disabled="loading" @click="handleLogin">
          {{ loading ? '登录中...' : '登录' }}
        </button>
      </div>
    </div>
  </div>
</template>

<style scoped>
.login-page {
  min-height: 100vh;
  background: #fff;
  position: relative;
}

.back-btn {
  position: absolute;
  top: 16px;
  left: 16px;
  width: 36px;
  height: 36px;
  border: none;
  background: transparent;
  color: #1E293B;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  z-index: 10;
}

.login-content {
  padding: 60px 20px 40px;
  max-width: 440px;
  margin: 0 auto;
}

.login-card {
  background: #fff;
  border-radius: 16px;
  border: 1px solid #F0F0F0;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04);
  padding: 36px 32px 32px;
}

.login-title {
  font-size: 24px;
  font-weight: 700;
  color: #1A1A2E;
  text-align: center;
  margin: 0 0 6px;
}

.login-subtitle {
  font-size: 14px;
  color: #94A3B8;
  text-align: center;
  margin: 0 0 20px;
}

.error-banner {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 10px 14px;
  background: #FEF2F2;
  border: 1px solid #FECACA;
  border-radius: 8px;
  color: #DC2626;
  font-size: 13px;
  margin-bottom: 20px;
}

.form-group {
  margin-bottom: 16px;
}

.form-label {
  display: block;
  font-size: 13px;
  font-weight: 600;
  color: #333;
  margin-bottom: 6px;
}

.form-group input {
  width: 100%;
  padding: 10px 14px;
  border: 1px solid #E2E8F0;
  border-radius: 10px;
  font-size: 14px;
  outline: none;
  transition: border-color 0.2s;
  box-sizing: border-box;
  background: #fff;
}

.form-group input:focus {
  border-color: #55BB8A;
}

.login-btn {
  width: 100%;
  padding: 12px;
  background: #55BB8A;
  color: #fff;
  border: none;
  border-radius: 10px;
  font-size: 15px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.2s;
  margin-top: 8px;
}

.login-btn:hover:not(:disabled) {
  background: #4AA87A;
}

.login-btn:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}

@media (min-width: 768px) {
  .login-page {
    max-width: 500px;
    margin: 0 auto;
  }
}
</style>
