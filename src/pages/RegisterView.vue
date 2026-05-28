<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useAuthStore } from '@/stores/auth'

const router = useRouter()
const route = useRoute()
const authStore = useAuthStore()
const username = ref('')
const email = ref('')
const password = ref('')
const confirmPassword = ref('')
const inviteCode = ref('')
const loading = ref(false)
const errorMsg = ref('')

// 随机字符串用于禁用自动填充
const randomStr = Math.random().toString(36).slice(2, 8)

onMounted(() => {
  const code = route.query.code as string
  if (code) {
    inviteCode.value = code
  }
})

async function handleRegister() {
  errorMsg.value = ''
  if (username.value.trim().length < 2) { errorMsg.value = '用户名至少2个字符'; return }
  if (email.value.trim() && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.value)) { errorMsg.value = '请输入正确的邮箱'; return }
  if (password.value.length < 6) { errorMsg.value = '密码至少6位'; return }
  if (password.value !== confirmPassword.value) { errorMsg.value = '两次密码输入不一致'; return }

  loading.value = true
  try {
    const res = await authStore.register(username.value.trim(), email.value.trim() || '', password.value, inviteCode.value.trim().toUpperCase())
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
  <div class="auth-page">
    <div class="auth-card">
      <h1 class="auth-title">注册</h1>
      <p class="auth-subtitle">创建账号，开始薅羊毛之旅</p>

      <div v-if="errorMsg" class="error-msg">{{ errorMsg }}</div>

      <div class="form-group">
        <label>用户名</label>
        <input v-model="username" type="text" placeholder="请输入用户名" autocomplete="off" />
      </div>

      <div class="form-group">
        <label>邮箱（可选）</label>
        <input v-model="email" type="email" placeholder="请输入邮箱（可选）" autocomplete="off" />
      </div>

      <div class="form-group">
        <label>密码</label>
        <input v-model="password" type="password" placeholder="请输入密码（至少6位）" autocomplete="new-password" />
      </div>

      <div class="form-group">
        <label>确认密码</label>
        <input v-model="confirmPassword" type="password" placeholder="请再次输入密码" autocomplete="new-password" @keyup.enter="handleRegister" />
      </div>

      <div class="form-group">
        <label>邀请码（可选）</label>
        <input v-model="inviteCode" type="text" placeholder="请输入邀请码" autocomplete="off" />
      </div>

      <button class="btn btn-primary btn-block" :disabled="loading" @click="handleRegister">
        {{ loading ? '注册中...' : '注册' }}
      </button>

      <div class="auth-footer">
        已有账号？<router-link to="/login">立即登录</router-link>
      </div>
    </div>
  </div>
</template>

<style scoped>
.auth-page {
  display: flex;
  align-items: center;
  justify-content: center;
  min-height: calc(100vh - 120px);
  padding: 20px;
}

.auth-card {
  width: 100%;
  max-width: 400px;
  background: #fff;
  border-radius: 16px;
  padding: 36px 32px;
  border: 1px solid #f0f0f0;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04);
}

.auth-title {
  font-size: 24px;
  font-weight: 700;
  color: #1a1a2e;
  margin-bottom: 6px;
}

.auth-subtitle {
  font-size: 14px;
  color: #999;
  margin-bottom: 24px;
}

.error-msg {
  padding: 10px 14px;
  background: #fef2f2;
  border: 1px solid #fecaca;
  border-radius: 8px;
  color: #dc2626;
  font-size: 13px;
  margin-bottom: 16px;
}

.form-group {
  margin-bottom: 16px;
}

.form-group label {
  display: block;
  font-size: 13px;
  font-weight: 600;
  color: #333;
  margin-bottom: 6px;
}

.form-group input {
  width: 100%;
  padding: 10px 14px;
  border: 1px solid #e0e0e0;
  border-radius: 10px;
  font-size: 14px;
  outline: none;
  transition: border-color 0.2s;
}

.form-group input:focus {
  border-color: #1a1a1a;
}

.btn-block {
  width: 100%;
  padding: 11px;
  font-size: 15px;
  margin-top: 8px;
}

.auth-footer {
  text-align: center;
  margin-top: 20px;
  font-size: 14px;
  color: #999;
}

.auth-footer a {
  color: #1a1a1a;
  font-weight: 600;
}

@media (min-width: 768px) {
  .auth-page {
    background: transparent;
    max-width: 700px;
    margin: 0 auto;
    padding: 0;
  }
}
</style>
