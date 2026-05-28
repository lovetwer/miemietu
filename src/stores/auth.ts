import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import type { User } from '@/types'
import * as authApi from '@/api/auth'

export const useAuthStore = defineStore('auth', () => {
  const token = ref<string>(localStorage.getItem('token') || '')
  const user = ref<User | null>(null)

  const isLoggedIn = computed(() => !!token.value)
  const isAdmin = computed(() => user.value?.role === 'admin')

  async function login(emailOrUsername: string, password: string) {
    const isEmail = emailOrUsername.includes('@')
    const params: { email?: string; username?: string; password: string } = { password }
    if (isEmail) params.email = emailOrUsername
    else params.username = emailOrUsername

    const res = await authApi.login(params)
    if (res.code === 0 && res.data) {
      token.value = res.data.token
      user.value = res.data.user
      localStorage.setItem('token', res.data.token)
    }
    return res
  }

  async function register(username: string, email: string, password: string, inviteCode?: string) {
    const res = await authApi.register({ username, email, password, invite_code: inviteCode })
    if (res.code === 0 && res.data) {
      token.value = res.data.token
      user.value = res.data.user
      localStorage.setItem('token', res.data.token)
    }
    return res
  }

  async function fetchMe() {
    if (!token.value) return
    const res = await authApi.getMe()
    if (res.code === 0 && res.data) {
      user.value = res.data as User
    } else {
      logout()
    }
  }

  function logout() {
    token.value = ''
    user.value = null
    localStorage.removeItem('token')
  }

  return { token, user, isLoggedIn, isAdmin, login, register, fetchMe, logout }
})
