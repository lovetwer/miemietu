import { get, post, del } from './request'
import type { ApiResponse, PaginatedResponse } from '@/types'

export interface PddInvite {
  id: number
  user_id: number
  invite_code: string
  activity: string
  description: string
  status: number
  views: number
  copies: number
  created_at: string
  updated_at: string
  username?: string
  avatar?: string
}

export function getPddInvites(params?: {
  page?: number
  size?: number
  activity?: string
}): Promise<PaginatedResponse<PddInvite>> {
  return get('/pdd-invites', params as Record<string, string | number | undefined>)
}

export function createPddInvite(data: {
  invite_code: string
  activity?: string
  description?: string
}): Promise<ApiResponse<PddInvite>> {
  return post('/pdd-invites', data)
}

export function deletePddInvite(id: number): Promise<ApiResponse<null>> {
  return del(`/pdd-invites/${id}`)
}

export function copyPddInvite(id: number): Promise<ApiResponse<null>> {
  return post(`/pdd-invites/${id}/copy`)
}

export function getMyPddInvites(): Promise<ApiResponse<PddInvite[]>> {
  return get('/pdd-invites/my')
}
