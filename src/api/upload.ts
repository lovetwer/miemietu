import { getApiBase } from './request'

export interface UploadResult {
  url: string
  key: string
}

export type UploadFolder = 'titleimg' | 'contentimg' | 'headpic' | 'icon' | 'hotimg'

export async function uploadImage(file: File, type: UploadFolder = 'titleimg'): Promise<{ code: number; message: string; data: UploadResult | null }> {
  const formData = new FormData()
  formData.append('file', file)
  formData.append('type', type)

  const token = localStorage.getItem('token')
  const headers: Record<string, string> = {}
  if (token) {
    headers['Authorization'] = `Bearer ${token}`
  }

  const response = await fetch(`${getApiBase()}/upload`, {
    method: 'POST',
    headers,
    body: formData,
  })

  return response.json()
}

export async function uploadImageByUrl(url: string, type: UploadFolder = 'titleimg'): Promise<{ code: number; message: string; data: UploadResult | null }> {
  const token = localStorage.getItem('token')

  const response = await fetch(`${getApiBase()}/upload/url`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    },
    body: JSON.stringify({ url, type }),
  })

  return response.json()
}
