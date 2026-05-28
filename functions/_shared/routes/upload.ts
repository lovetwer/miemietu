/// <reference types="@cloudflare/workers-types" />
import { json, error } from '../utils/response'
import { requireAuth } from '../middleware/auth'
import { putObjectViaS3 } from '../utils/s3'
import type { Env, JwtPayload } from '../types'

const ALLOWED_TYPES = ['image/jpeg', 'image/jpg', 'image/png', 'image/webp', 'image/gif']
const ALLOWED_EXTS = ['jpg', 'jpeg', 'png', 'webp', 'gif']
const MAX_SIZE = 2 * 1024 * 1024
const VALID_FOLDERS = ['titleimg', 'contentimg', 'headpic', 'icon', 'hotimg', 'proofimg']
const MAX_UPLOADS_PER_MINUTE = 10

async function checkUploadLimit(env: Env, userId: number): Promise<boolean> {
  const oneMinuteAgo = new Date(Date.now() - 60000).toISOString()
  const result = await env.DB.prepare(
    'SELECT COUNT(*) as count FROM upload_logs WHERE user_id = ? AND created_at > ?'
  ).bind(userId, oneMinuteAgo).first() as { count: number } | null
  return (result?.count || 0) < MAX_UPLOADS_PER_MINUTE
}

async function logUpload(env: Env, userId: number): Promise<void> {
  await env.DB.prepare(
    'INSERT INTO upload_logs (user_id, created_at) VALUES (?, datetime(\'now\'))'
  ).bind(userId).run()
}

function getFolder(type: string | null): string {
  if (type && VALID_FOLDERS.includes(type)) return type
  return 'titleimg'
}

function generateKey(folder: string, ext: string): string {
  const random = Math.random().toString(36).substring(2, 10)
  const timestamp = Date.now().toString(36)
  return `${folder}/${timestamp}${random}.${ext}`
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

export async function handleUpload(request: Request, env: Env): Promise<Response> {
  const auth = await requireAuth(request, env)
  if (auth instanceof Response) return auth

  const userId = Number((auth as JwtPayload).sub)
  const canUpload = await checkUploadLimit(env, userId)
  if (!canUpload) {
    return error('上传太频繁，请稍后再试', 429)
  }

  if (request.method !== 'POST') {
    return error('方法不允许', 405)
  }

  const contentType = request.headers.get('content-type') || ''
  if (!contentType.includes('multipart/form-data')) {
    return error('请使用 multipart/form-data 格式上传', 400)
  }

  const formData = await request.formData()
  const file = formData.get('file') as File | null
  const type = formData.get('type') as string | null

  if (!file) {
    return error('请选择要上传的文件', 400)
  }

  const ext = (file.name.split('.').pop() || '').toLowerCase()
  const isAllowedType = ALLOWED_TYPES.includes(file.type)
  const isAllowedExt = ALLOWED_EXTS.includes(ext)
  if (!isAllowedType && !isAllowedExt) {
    return error('仅支持 jpg、png、webp、gif 格式', 400)
  }

  if (file.size > MAX_SIZE) {
    return error('文件大小不能超过 2MB', 400)
  }

  const folder = getFolder(type)
  const key = generateKey(folder, ext || 'jpg')
  const arrayBuffer = await file.arrayBuffer()

  const fileContentType = file.type || `image/${ext === 'jpg' ? 'jpeg' : (ext || 'jpeg')}`
  const ok = await putObject(env, key, arrayBuffer, fileContentType)
  if (!ok) {
    return error('上传到存储失败', 500)
  }

  await logUpload(env, userId)

  const imageUrl = `https://${env.IMAGE_DOMAIN}/${key}`

  return json({ url: imageUrl, key })
}

export async function handleUploadByUrl(request: Request, env: Env): Promise<Response> {
  const auth = await requireAuth(request, env)
  if (auth instanceof Response) return auth

  const userId = Number((auth as JwtPayload).sub)
  const canUpload = await checkUploadLimit(env, userId)
  if (!canUpload) {
    return error('上传太频繁，请稍后再试', 429)
  }

  if (request.method !== 'POST') {
    return error('方法不允许', 405)
  }

  const body = await request.json() as { url?: string; type?: string }
  if (!body.url) {
    return error('请提供图片 URL', 400)
  }

  const imageResponse = await fetch(body.url)
  if (!imageResponse.ok) {
    return error('无法获取远程图片', 400)
  }

  const ct = imageResponse.headers.get('content-type') || ''
  if (!ALLOWED_TYPES.some(t => ct.includes(t))) {
    return error('仅支持 jpg、png、webp、gif 格式', 400)
  }

  const blob = await imageResponse.blob()
  if (blob.size > MAX_SIZE) {
    return error('文件大小不能超过 2MB', 400)
  }

  const ext = ct.split('/').pop() || 'jpg'
  const folder = getFolder(body.type || null)
  const key = generateKey(folder, ext)
  const arrayBuffer = await blob.arrayBuffer()

  const ok = await putObject(env, key, arrayBuffer, ct)
  if (!ok) {
    return error('上传到存储失败', 500)
  }

  await logUpload(env, userId)

  const imageUrl = `https://${env.IMAGE_DOMAIN}/${key}`

  return json({ url: imageUrl, key })
}
