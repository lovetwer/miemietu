import { get, post, put } from './request'
import type { AuthResponse, User, ApiResponse } from '@/types'

export function login(data: { email?: string; username?: string; password: string }) {
  return post<AuthResponse>('/auth/login', data)
}

export function register(data: { username: string; email: string; password: string; invite_code?: string }) {
  return post<AuthResponse>('/auth/register', data)
}

export function getMe() {
  return get<User>('/auth/me')
}

export function updateProfile(data: { avatar?: string; username?: string; email?: string }) {
  return put<User>('/auth/profile', data)
}

export interface DeviceLoginResponse {
  token: string
  user: User
  isNew: boolean
  credentials?: { username: string; password: string }
}

export function deviceLogin(data: { device_id: string; platform: string; user_agent: string }) {
  return post<DeviceLoginResponse>('/auth/device', data)
}
