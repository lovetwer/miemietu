<script setup lang="ts">
import { useRouter } from 'vue-router'
import OneClickLogin from '@/components/OneClickLogin.vue'

const router = useRouter()
</script>

<template>
  <div class="login-page">
    <!-- 关闭按钮 -->
    <button class="close-btn" @click="router.back()">
      <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
        <path d="M18 6L6 18M6 6l12 12"/>
      </svg>
    </button>

    <div class="login-content">
      <!-- Logo -->
      <div class="logo-section">
        <div class="logo-wrap">
          <img src="/icon/logo.png" alt="咩咩兔" class="logo-img" />
        </div>
        <h1 class="brand-title">
          <span class="brand-dark">咩咩</span><span class="brand-green">兔</span>
        </h1>
      </div>

      <!-- 一键登录 -->
      <OneClickLogin />

      <!-- 分割线 -->
      <div class="divider">
        <span>其他方式登录</span>
      </div>

      <!-- 登录选项 -->
      <div class="login-options">
        <router-link to="/login/account" class="option-btn">
          <svg width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="#64748B" stroke-width="1.5">
            <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/>
            <circle cx="12" cy="7" r="4"/>
          </svg>
          <span>账号登录</span>
        </router-link>
        <router-link to="/login/email" class="option-btn">
          <svg width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="#64748B" stroke-width="1.5">
            <path d="M4 4h16c1.1 0 2 .9 2 2v12c0 1.1-.9 2-2 2H4c-1.1 0-2-.9-2-2V6c0-1.1.9-2 2-2z"/>
            <polyline points="22,6 12,13 2,6"/>
          </svg>
          <span>邮箱登录</span>
        </router-link>
      </div>

      <!-- 注册链接 -->
      <div class="register-link">
        还没有账号？<router-link to="/register">立即注册</router-link>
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

.close-btn {
  position: absolute;
  top: 16px;
  left: 16px;
  width: 36px;
  height: 36px;
  border: none;
  background: rgba(148, 163, 184, 0.1);
  border-radius: 50%;
  color: #94A3B8;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  z-index: 10;
}

.login-content {
  padding: 80px 32px 40px;
  max-width: 400px;
  margin: 0 auto;
}

/* Logo */
.logo-section {
  text-align: center;
  margin-bottom: 40px;
}

.logo-wrap {
  width: 56px;
  height: 56px;
  background: #F0FDF4;
  border-radius: 14px;
  display: flex;
  align-items: center;
  justify-content: center;
  margin: 0 auto 10px;
  padding: 10px;
}

.logo-img {
  width: 100%;
  height: 100%;
  object-fit: contain;
}

.brand-title {
  font-size: 22px;
  font-weight: 800;
  margin: 0;
}

.brand-dark {
  color: #1E293B;
}

.brand-green {
  color: #55BB8A;
}

/* 分割线 */
.divider {
  display: flex;
  align-items: center;
  margin: 32px 0 28px;
  color: #94A3B8;
  font-size: 12px;
}

.divider::before,
.divider::after {
  content: '';
  flex: 1;
  height: 1px;
  background: #E2E8F0;
}

.divider span {
  padding: 0 16px;
}

/* 登录选项 */
.login-options {
  display: flex;
  gap: 16px;
}

.option-btn {
  flex: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 6px;
  padding: 16px;
  background: #fff;
  border: 1px solid #E2E8F0;
  border-radius: 12px;
  cursor: pointer;
  transition: all 0.2s;
}

.option-btn:hover {
  border-color: #55BB8A;
  background: #F0FDF4;
}

.option-btn span {
  font-size: 12px;
  color: #64748B;
}

/* 注册链接 */
.register-link {
  text-align: center;
  margin-top: 40px;
  font-size: 14px;
  color: #94A3B8;
}

.register-link a {
  color: #55BB8A;
  font-weight: 600;
  text-decoration: none;
}

.register-link a:hover {
  text-decoration: underline;
}

@media (min-width: 768px) {
  .login-page {
    max-width: 500px;
    margin: 0 auto;
  }
}
</style>
