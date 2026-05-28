import { get, post, del } from './request'
import type { ApiResponse, PaginatedResponse } from '@/types'

export interface Message {
  id: number
  user_id: number | null
  type: string
  title: string
  content: string
  is_read: number
  created_at: string
  username?: string
}

export interface MessageListData {
  list: Message[]
  total: number
  unread: number
}

export function getMessages(params?: {
  page?: number
  size?: number
  type?: string
}): Promise<ApiResponse<MessageListData>> {
  return get('/messages', params as Record<string, string | number | undefined>)
}

export function readMessage(id: number): Promise<ApiResponse<null>> {
  return post(`/messages/${id}/read`)
}

export function readAllMessages(): Promise<ApiResponse<null>> {
  return post('/messages/read-all')
}

export function deleteMessage(id: number): Promise<ApiResponse<null>> {
  return del(`/messages/${id}`)
}

export function adminSendMessage(data: {
  type?: string
  title: string
  content: string
  user_id?: number | null
}): Promise<ApiResponse<null>> {
  return post('/admin/messages', data)
}

export function adminGetMessages(params?: {
  page?: number
  size?: number
}): Promise<PaginatedResponse<Message>> {
  return get('/admin/messages', params as Record<string, string | number | undefined>)
}

export function adminDeleteMessage(id: number): Promise<ApiResponse<null>> {
  return del(`/admin/messages/${id}`)
}
