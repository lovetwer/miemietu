import { get, post, del } from './request'
import type { Feedback, PaginatedData } from '@/types'

export function getFeedbackList(yangmaoId: number, params?: { page?: number; size?: number }) {
  return get<PaginatedData<Feedback>>(`/yangmao/${yangmaoId}/feedback`, {
    page: params?.page || 1,
    size: params?.size || 20,
  })
}

export function createFeedback(yangmaoId: number, data: { content: string; rating?: number }) {
  return post<Feedback>(`/yangmao/${yangmaoId}/feedback`, data)
}

export function deleteFeedback(id: number) {
  return del<null>(`/feedback/${id}`)
}
