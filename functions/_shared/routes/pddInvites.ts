/// <reference types="@cloudflare/workers-types" />
import { json, error, paginated, notFound, forbidden } from '../utils/response'
import { getAuthUser } from '../middleware/auth'
import type { Env } from '../types'

export async function handleListPddInvites(request: Request, env: Env): Promise<Response> {
  const url = new URL(request.url)
  const page = Math.max(1, parseInt(url.searchParams.get('page') || '1'))
  const size = Math.min(50, Math.max(1, parseInt(url.searchParams.get('size') || '20')))
  const activity = url.searchParams.get('activity') || ''

  let where = 'WHERE p.status = 1'
  const params: (string | number)[] = []

  if (activity) {
    where += ' AND p.activity = ?'
    params.push(activity)
  }

  const countResult = await env.DB.prepare(
    `SELECT COUNT(*) as total FROM pdd_invites p ${where}`
  ).bind(...params).first() as { total: number }

  const total = countResult?.total || 0
  const offset = (page - 1) * size

  const list = await env.DB.prepare(
    `SELECT p.*, u.username, u.avatar
     FROM pdd_invites p
     LEFT JOIN users u ON p.user_id = u.id
     ${where}
     ORDER BY p.created_at DESC
     LIMIT ? OFFSET ?`
  ).bind(...params, size, offset).all()

  return paginated(list.results || [], total, page, size)
}

export async function handleCreatePddInvite(request: Request, env: Env): Promise<Response> {
  const payload = await getAuthUser(request, env)
  if (!payload) return error('未登录', 401, 401)

  const body = await request.json() as {
    invite_code?: string
    activity?: string
    description?: string
  }

  const { invite_code, activity, description } = body

  if (!invite_code || invite_code.trim().length === 0) {
    return error('邀请码不能为空')
  }

  if (invite_code.trim().length > 100) {
    return error('邀请码不能超过100个字符')
  }

  const result = await env.DB.prepare(
    `INSERT INTO pdd_invites (user_id, invite_code, activity, description)
     VALUES (?, ?, ?, ?)`
  ).bind(
    payload.sub,
    invite_code.trim(),
    activity || '百亿补贴组队',
    description || ''
  ).run()

  const item = await env.DB.prepare(
    `SELECT p.*, u.username, u.avatar
     FROM pdd_invites p
     LEFT JOIN users u ON p.user_id = u.id
     WHERE p.id = ?`
  ).bind(result.meta.last_row_id).first()

  return json(item, 0, '发布成功')
}

export async function handleDeletePddInvite(request: Request, env: Env): Promise<Response> {
  const payload = await getAuthUser(request, env)
  if (!payload) return error('未登录', 401, 401)

  const url = new URL(request.url)
  const pathParts = url.pathname.split('/')
  const id = parseInt(pathParts[pathParts.length - 1])

  if (isNaN(id)) return error('无效的ID')

  const item = await env.DB.prepare('SELECT * FROM pdd_invites WHERE id = ?').bind(id).first() as any
  if (!item) return notFound()

  if (item.user_id !== Number(payload.sub) && payload.role !== 'admin') {
    return forbidden()
  }

  await env.DB.prepare('DELETE FROM pdd_invites WHERE id = ?').bind(id).run()

  return json(null, 0, '删除成功')
}

export async function handleCopyPddInvite(request: Request, env: Env): Promise<Response> {
  const url = new URL(request.url)
  const pathParts = url.pathname.split('/')
  const id = parseInt(pathParts[pathParts.length - 2])

  if (isNaN(id)) return error('无效的ID')

  const item = await env.DB.prepare('SELECT * FROM pdd_invites WHERE id = ?').bind(id).first()
  if (!item) return notFound()

  await env.DB.prepare('UPDATE pdd_invites SET copies = copies + 1 WHERE id = ?').bind(id).run()

  return json(null, 0, '复制成功')
}

export async function handleMyPddInvites(request: Request, env: Env): Promise<Response> {
  const payload = await getAuthUser(request, env)
  if (!payload) return error('未登录', 401, 401)

  const list = await env.DB.prepare(
    `SELECT * FROM pdd_invites WHERE user_id = ? ORDER BY created_at DESC LIMIT 20`
  ).bind(payload.sub).all()

  return json(list.results || [])
}
