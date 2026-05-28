import { request, get, del, post } from './request'
import type { AppVersion } from '@/types'

export function uploadApk(formData: FormData) {
  return request<AppVersion>('/admin/app-version', {
    method: 'POST',
    body: formData,
  })
}

export function presignApk(versionCode: number) {
  return post<{ presigned_url: string; key: string; apk_url: string }>('/admin/app-version/presign', {
    version_code: versionCode,
  })
}

export function confirmApkUpload(data: {
  version_name: string
  version_code: number
  apk_url: string
  apk_key: string
  apk_size: number
  changelog: string
  force_update: number
}) {
  return post<AppVersion>('/admin/app-version/confirm', data)
}

export function getAppVersions() {
  return get<AppVersion[]>('/admin/app-versions')
}

export function deleteAppVersion(id: number) {
  return del<null>(`/admin/app-version/${id}`)
}

export function getLatestAppVersion() {
  return get<AppVersion>('/app/latest')
}