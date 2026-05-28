import { get, put, del } from './request'
import type { Yangmao, User, PaginatedData, DashboardData } from '@/types'

export function getDashboard() {
  return get<DashboardData>('/admin/dashboard')
}

export function getAdminYangmaoList(params: {
  page?: number; size?: number; status?: string; keyword?: string;
}) {
  return get<PaginatedData<Yangmao>>('/admin/yangmao', {
    page: params.page || 1,
    size: params.size || 20,
    status: params.status,
    keyword: params.keyword,
  })
}

export function approveYangmao(id: number) {
  return put<null>(`/admin/yangmao/${id}/approve`)
}

export function rejectYangmao(id: number, reason: string) {
  return put<null>(`/admin/yangmao/${id}/reject`, { reason })
}

export function adminDeleteYangmao(id: number) {
  return del<null>(`/admin/yangmao/${id}`)
}

export function getAdminUserList(params: {
  page?: number; size?: number; keyword?: string; status?: string;
}) {
  return get<PaginatedData<User>>('/admin/users', {
    page: params.page || 1,
    size: params.size || 20,
    keyword: params.keyword,
    status: params.status,
  })
}

export function banUser(id: number) {
  return put<null>(`/admin/users/${id}/ban`)
}

export function updateUserRole(id: number, role: string) {
  return put<null>(`/admin/users/${id}/role`, { role })
}

export function getVisitorStats(date?: string) {
  return get<VisitorStats>(`/admin/visitors/stats`, { date })
}

export function getVisitorList(params: {
  page?: number; size?: number; date?: string;
}) {
  return get<VisitorListResponse>('/admin/visitors', {
    page: params.page || 1,
    size: params.size || 20,
    date: params.date,
  })
}

export interface VisitorStats {
  todayVisitors: number
  todayNewUsers: number
  totalVisitors: number
  topIps: Array<{ ip: string; count: number; last_visit: string }>
  hourlyStats: Array<{ hour: string; count: number }>
}

export interface VisitorItem {
  id: number
  ip: string
  user_agent: string
  url: string
  created_at: string
  user_id: number | null
  username: string | null
}

export interface VisitorListResponse {
  list: VisitorItem[]
  total: number
  page: number
  size: number
}
