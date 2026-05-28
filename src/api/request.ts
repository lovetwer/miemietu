import { useAuthStore } from '@/stores/auth'
import type { ApiResponse } from '@/types'

const BASE_URL = '/api/v1'

export function getApiBase(): string {
  return BASE_URL
}

export async function request<T>(
  url: string,
  options: RequestInit = {}
): Promise<ApiResponse<T>> {
  const authStore = useAuthStore()
  const headers: Record<string, string> = {}

  if (!(options.body instanceof FormData)) {
    headers['Content-Type'] = 'application/json'
  }

  Object.assign(headers, options.headers as Record<string, string> || {})

  if (authStore.token) {
    headers['Authorization'] = `Bearer ${authStore.token}`
  }

  const response = await fetch(`${BASE_URL}${url}`, {
    ...options,
    headers,
  })

  const data: ApiResponse<T> = await response.json()

  if (response.status === 401) {
    authStore.logout()
  }

  return data
}

export function get<T>(url: string, params?: Record<string, string | number | undefined>) {
  let queryString = ''
  if (params) {
    const filtered = Object.entries(params).filter(([, v]) => v !== undefined && v !== '')
    if (filtered.length > 0) {
      queryString = '?' + filtered.map(([k, v]) => `${k}=${encodeURIComponent(String(v))}`).join('&')
    }
  }
  return request<T>(url + queryString, { method: 'GET' })
}

export function post<T>(url: string, body?: unknown) {
  return request<T>(url, {
    method: 'POST',
    body: body ? JSON.stringify(body) : undefined,
  })
}

export function put<T>(url: string, body?: unknown) {
  return request<T>(url, {
    method: 'PUT',
    body: body ? JSON.stringify(body) : undefined,
  })
}

export function del<T>(url: string) {
  return request<T>(url, { method: 'DELETE' })
}

export default { get, post, put, del, request }
