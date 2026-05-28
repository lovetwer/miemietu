import { get, post, put, del } from './request'
import type { Yangmao } from '@/types'

export function createGuide(data: {
  title: string;
  earnings: string;
  content: string;
  cover_image?: string;
  source_url?: string;
  difficulty?: string;
}) {
  return post<Yangmao>('/admin/guides', data)
}

export function updateGuide(id: number, data: {
  title?: string;
  earnings?: string;
  content?: string;
  cover_image?: string;
  source_url?: string;
  difficulty?: string;
}) {
  return put<Yangmao>(`/admin/guides/${id}`, data)
}

export function deleteGuide(id: number) {
  return del<null>(`/admin/guides/${id}`)
}

export function getGuideList(params: {
  page?: number;
  size?: number;
  keyword?: string;
}) {
  return get<any>('/admin/guides', {
    page: params.page || 1,
    size: params.size || 20,
    keyword: params.keyword,
  })
}
