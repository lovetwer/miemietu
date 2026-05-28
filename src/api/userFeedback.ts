import { get, post, del } from './request'
import type { ApiResponse, PaginatedResponse } from '@/types'

export interface UserFeedback {
  id: number
  user_id: number | null
  type: string
  content: string
  contact: string
  status: number
  reply: string
  created_at: string
  updated_at: string
  username?: string
  avatar?: string
}

export function submitFeedback(data: {
  type: string
  content: string
  contact?: string
}): Promise<ApiResponse<null>> {
  return post('/feedbacks', data)
}

export function getAdminFeedbacks(params?: {
  page?: number
  size?: number
  status?: number
}): Promise<PaginatedResponse<UserFeedback>> {
  return get('/admin/feedbacks', params as Record<string, string | number | undefined>)
}

export function replyFeedback(id: number, reply: string): Promise<ApiResponse<null>> {
  return post(`/admin/feedbacks/${id}/reply`, { reply })
}

export function deleteAdminFeedback(id: number): Promise<ApiResponse<null>> {
  return del(`/admin/feedbacks/${id}`)
}
