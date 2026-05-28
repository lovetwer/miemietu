import { request } from './request'

export interface HotActivity {
  id: number
  title: string
  description: string
  color: string
  image_url: string
  link_url: string
  sort_order: number
  is_active: number
  created_at: string
  updated_at: string
}

export function getHotActivities() {
  return request<HotActivity[]>('/hot-activities')
}

export function adminGetHotActivities() {
  return request<HotActivity[]>('/admin/hot-activities?all=1')
}

export function adminCreateHotActivity(data: Partial<HotActivity>) {
  return request<{ id: number }>('/admin/hot-activities', {
    method: 'POST',
    body: JSON.stringify(data),
  })
}

export function adminUpdateHotActivity(id: number, data: Partial<HotActivity>) {
  return request<{ success: boolean }>(`/admin/hot-activities/${id}`, {
    method: 'PUT',
    body: JSON.stringify(data),
  })
}

export function adminDeleteHotActivity(id: number) {
  return request<{ success: boolean }>(`/admin/hot-activities/${id}`, {
    method: 'DELETE',
  })
}
