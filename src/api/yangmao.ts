import { get, post, put, del } from './request'
import type { Yangmao, PaginatedData, ApiResponse } from '@/types'

export function getYangmaoList(params: {
  page?: number; size?: number; category?: string;
  status?: string; keyword?: string; sort?: string;
}) {
  const query: Record<string, string | number | undefined> = {
    page: params.page || 1,
    size: params.size || 20,
    category: params.category,
    status: params.status || 'approved',
    keyword: params.keyword,
    sort: params.sort || 'newest',
  }
  return get<PaginatedData<Yangmao>>('/yangmao', query)
}

export function getYangmaoDetail(id: number) {
  return get<Yangmao>(`/yangmao/${id}`)
}

export function createYangmao(data: {
  title: string; earnings: string; category: string;
  content: string; cover_image?: string; source_url?: string; difficulty?: string;
}) {
  return post<Yangmao>('/yangmao', data)
}

export function updateYangmao(id: number, data: Record<string, string>) {
  return put<Yangmao>(`/yangmao/${id}`, data)
}

export function deleteYangmao(id: number) {
  return del<null>(`/yangmao/${id}`)
}
