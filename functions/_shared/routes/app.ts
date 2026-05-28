/// <reference types="@cloudflare/workers-types" />
import { json, error, notFound } from '../utils/response'
import { requireAdmin } from '../middleware/admin'
import { putObjectViaS3, generatePresignedPutUrl } from '../utils/s3'
import { deleteR2Object, extractR2Key } from '../utils/r2delete'
import type { Env } from '../types'

function generateApkKey(versionCode: string, ext: string): string {
  const ts = Date.now().toString(36)
  const rnd = Math.random().toString(36).substring(2, 8)
  return `apk/${versionCode}_${ts}${rnd}.${ext}`
}

async function putObject(env: Env, key: string, body: ArrayBuffer, contentType: string): Promise<boolean> {
  if (env.R2_ACCOUNT_ID && env.R2_ACCESS_KEY_ID && env.R2_SECRET_ACCESS_KEY) {
    try {
      const ok = await putObjectViaS3(
        env.R2_ACCOUNT_ID,
        env.R2_ACCESS_KEY_ID,
        env.R2_SECRET_ACCESS_KEY,
        'miemietu',
        key,
        body,
        contentType
      )
      if (ok) return true
      console.warn('S3 upload returned false, falling back to internal binding')
    } catch (e: any) {
      console.warn('S3 upload error, falling back to internal binding:', e?.message || String(e))
    }
  }

  try {
    await env.BUCKET.put(key, body, {
      httpMetadata: { contentType },
    })
    return true
  } catch (e: any) {
    console.error('R2 internal binding upload error:', e?.message || String(e))
    return false
  }
}

export async function handleAdminUploadApk(request: Request, env: Env): Promise<Response> {
  const admin = await requireAdmin(request, env)
  if (admin instanceof Response) return admin

  if (request.method !== 'POST') {
    return error('方法不允许', 405)
  }

  const contentType = request.headers.get('content-type') || ''
  if (!contentType.includes('multipart/form-data')) {
    return error('请使用 multipart/form-data 格式上传', 400)
  }

  const formData = await request.formData()
  const file = formData.get('file') as File | null
  const versionName = (formData.get('version_name') as string) || ''
  const versionCode = parseInt((formData.get('version_code') as string) || '0')
  const changelog = (formData.get('changelog') as string) || ''
  const forceUpdate = parseInt((formData.get('force_update') as string) || '0')

  if (!file) {
    return error('请选择要上传的 APK 文件', 400)
  }

  if (!versionName || !versionCode) {
    return error('请填写版本名称和版本号', 400)
  }

  const validTypes = [
    'application/vnd.android.package-archive',
    'application/octet-stream',
    'application/x-apk',
  ]

  const fileExt = file.name.split('.').pop()?.toLowerCase() || 'apk'
  if (fileExt !== 'apk') {
    return error('仅支持 APK 文件', 400)
  }

  const MAX_SIZE = 200 * 1024 * 1024
  if (file.size > MAX_SIZE) {
    return error('文件大小不能超过 200MB', 400)
  }

  const key = generateApkKey(String(versionCode), 'apk')
  const arrayBuffer = await file.arrayBuffer()

  console.log('Uploading APK:', key, 'size:', file.size, 'bucket:', env.BUCKET ? 'connected' : 'missing')

  const ok = await putObject(env, key, arrayBuffer, validTypes[0])
  if (!ok) {
    return error('上传到存储失败，请检查 R2 配置', 500)
  }

  console.log('APK uploaded successfully:', key)

  const apkUrl = `https://${env.IMAGE_DOMAIN}/${key}`

  const result = await env.DB.prepare(
    `INSERT INTO app_versions (version_name, version_code, apk_url, apk_key, apk_size, changelog, force_update)
     VALUES (?, ?, ?, ?, ?, ?, ?)`
  ).bind(versionName, versionCode, apkUrl, key, file.size, changelog, forceUpdate).run()

  const item = await env.DB.prepare('SELECT * FROM app_versions WHERE id = ?')
    .bind(result.meta.last_row_id).first()

  return json(item, 0, '上传成功')
}

export async function handleAdminApkPresign(request: Request, env: Env): Promise<Response> {
  const admin = await requireAdmin(request, env)
  if (admin instanceof Response) return admin

  if (request.method !== 'POST') return error('方法不允许', 405)

  if (!env.R2_ACCOUNT_ID || !env.R2_ACCESS_KEY_ID || !env.R2_SECRET_ACCESS_KEY) {
    return error('R2 S3 凭证未配置', 500)
  }

  const body = await request.json() as { version_code?: number }
  const versionCode = body.version_code || 0
  if (!versionCode) return error('请提供版本号', 400)

  const key = generateApkKey(String(versionCode), 'apk')

  const presignedUrl = await generatePresignedPutUrl(
    env.R2_ACCOUNT_ID,
    env.R2_ACCESS_KEY_ID,
    env.R2_SECRET_ACCESS_KEY,
    'miemietu',
    key,
    'application/vnd.android.package-archive',
    600
  )

  const apkUrl = `https://${env.IMAGE_DOMAIN}/${key}`

  return json({ presigned_url: presignedUrl, key, apk_url: apkUrl })
}

export async function handleAdminApkConfirm(request: Request, env: Env): Promise<Response> {
  const admin = await requireAdmin(request, env)
  if (admin instanceof Response) return admin

  if (request.method !== 'POST') return error('方法不允许', 405)

  const body = await request.json() as {
    version_name?: string
    version_code?: number
    apk_url?: string
    apk_key?: string
    apk_size?: number
    changelog?: string
    force_update?: number
  }

  const { version_name, version_code, apk_url, apk_key, apk_size, changelog, force_update } = body

  if (!version_name || !version_code || !apk_url || !apk_key) {
    return error('缺少必要参数', 400)
  }

  const result = await env.DB.prepare(
    `INSERT INTO app_versions (version_name, version_code, apk_url, apk_key, apk_size, changelog, force_update)
     VALUES (?, ?, ?, ?, ?, ?, ?)`
  ).bind(version_name, version_code, apk_url, apk_key, apk_size || 0, changelog || '', force_update || 0).run()

  const item = await env.DB.prepare('SELECT * FROM app_versions WHERE id = ?')
    .bind(result.meta.last_row_id).first()

  return json(item, 0, '上传成功')
}

export async function handleAdminListAppVersions(request: Request, env: Env): Promise<Response> {
  const admin = await requireAdmin(request, env)
  if (admin instanceof Response) return admin

  const list = await env.DB.prepare(
    'SELECT * FROM app_versions ORDER BY version_code DESC, created_at DESC'
  ).all()

  return json(list.results || [])
}

export async function handleAdminDeleteAppVersion(request: Request, env: Env): Promise<Response> {
  const admin = await requireAdmin(request, env)
  if (admin instanceof Response) return admin

  const url = new URL(request.url)
  const pathParts = url.pathname.split('/')
  const id = parseInt(pathParts[pathParts.length - 1])

  const item = await env.DB.prepare('SELECT * FROM app_versions WHERE id = ?').bind(id).first()
  if (!item) return notFound()

  try {
    const apkKey = ((item as Record<string, unknown>).apk_key as string) || ''
    const r2Key = extractR2Key(apkKey, env.IMAGE_DOMAIN)
    if (r2Key) {
      await deleteR2Object(env, r2Key)
    }
  } catch {
    // Ignore R2 deletion errors
  }

  await env.DB.prepare('DELETE FROM app_versions WHERE id = ?').bind(id).run()

  return json(null, 0, '删除成功')
}

export async function handleGetLatestAppVersion(request: Request, env: Env): Promise<Response> {
  const item = await env.DB.prepare(
    "SELECT id, version_name, version_code, apk_url, apk_size, changelog, force_update, downloads, created_at FROM app_versions WHERE status = 1 ORDER BY version_code DESC LIMIT 1"
  ).first()

  if (!item) {
    return json(null, 0, '暂无版本')
  }

  return json(item)
}