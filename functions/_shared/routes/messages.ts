/// <reference types="@cloudflare/workers-types" />
import { json, error, paginated, notFound } from '../utils/response'
import { getAuthUser } from '../middleware/auth'
import { requireAdmin } from '../middleware/admin'
import type { Env } from '../types'

export async function handleListMessages(request: Request, env: Env): Promise<Response> {
  const payload = await getAuthUser(request, env)
  if (!payload) return error('未登录', 401, 401)

  const url = new URL(request.url)
  const page = Math.max(1, parseInt(url.searchParams.get('page') || '1'))
  const size = Math.min(50, Math.max(1, parseInt(url.searchParams.get('size') || '20')))
  const type = url.searchParams.get('type') || ''

  let where = 'WHERE (m.user_id = ? OR m.user_id IS NULL)'
  const params: (string | number)[] = [payload.sub]

  if (type) {
    where += ' AND m.type = ?'
    params.push(type)
  }

  const countResult = await env.DB.prepare(
    `SELECT COUNT(*) as total FROM messages m ${where}`
  ).bind(...params).first() as { total: number }

  const total = countResult?.total || 0
  const offset = (page - 1) * size

  const list = await env.DB.prepare(
    `SELECT m.* FROM messages m ${where} ORDER BY m.created_at DESC LIMIT ? OFFSET ?`
  ).bind(...params, size, offset).all()

  const unreadCount = await env.DB.prepare(
    `SELECT COUNT(*) as count FROM messages WHERE (user_id = ? OR user_id IS NULL) AND is_read = 0`
  ).bind(payload.sub).first() as { count: number }

  return json({
    list: list.results || [],
    total,
    unread: unreadCount?.count || 0,
  })
}

export async function handleReadMessage(request: Request, env: Env): Promise<Response> {
  const payload = await getAuthUser(request, env)
  if (!payload) return error('未登录', 401, 401)

  const url = new URL(request.url)
  const pathParts = url.pathname.split('/')
  const id = parseInt(pathParts[pathParts.length - 2])

  if (isNaN(id)) return error('无效的ID')

  await env.DB.prepare(
    `UPDATE messages SET is_read = 1 WHERE id = ? AND (user_id = ? OR user_id IS NULL)`
  ).bind(id, payload.sub).run()

  return json(null, 0, '已读')
}

export async function handleReadAllMessages(request: Request, env: Env): Promise<Response> {
  const payload = await getAuthUser(request, env)
  if (!payload) return error('未登录', 401, 401)

  await env.DB.prepare(
    `UPDATE messages SET is_read = 1 WHERE (user_id = ? OR user_id IS NULL) AND is_read = 0`
  ).bind(payload.sub).run()

  return json(null, 0, '全部已读')
}

export async function handleDeleteMessage(request: Request, env: Env): Promise<Response> {
  const payload = await getAuthUser(request, env)
  if (!payload) return error('未登录', 401, 401)

  const url = new URL(request.url)
  const pathParts = url.pathname.split('/')
  const id = parseInt(pathParts[pathParts.length - 1])

  if (isNaN(id)) return error('无效的ID')

  await env.DB.prepare(
    `DELETE FROM messages WHERE id = ? AND (user_id = ? OR user_id IS NULL)`
  ).bind(id, payload.sub).run()

  return json(null, 0, '删除成功')
}

export async function handleAdminSendMessage(request: Request, env: Env): Promise<Response> {
  const admin = await requireAdmin(request, env)
  if (admin instanceof Response) return admin

  const body = await request.json() as {
    type?: string
    title?: string
    content?: string
    user_id?: number | null
  }

  const { type, title, content, user_id } = body

  if (!title || !title.trim()) return error('请输入标题')
  if (!content || !content.trim()) return error('请输入内容')

  await env.DB.prepare(
    `INSERT INTO messages (user_id, type, title, content) VALUES (?, ?, ?, ?)`
  ).bind(user_id || null, type || 'system', title.trim(), content.trim()).run()

  return json(null, 0, '发送成功')
}

export async function handleAdminListMessages(request: Request, env: Env): Promise<Response> {
  const admin = await requireAdmin(request, env)
  if (admin instanceof Response) return admin

  const url = new URL(request.url)
  const page = Math.max(1, parseInt(url.searchParams.get('page') || '1'))
  const size = Math.min(50, Math.max(1, parseInt(url.searchParams.get('size') || '20')))

  const countResult = await env.DB.prepare(
    `SELECT COUNT(*) as total FROM messages`
  ).first() as { total: number }

  const total = countResult?.total || 0
  const offset = (page - 1) * size

  const list = await env.DB.prepare(
    `SELECT m.*, u.username FROM messages m LEFT JOIN users u ON m.user_id = u.id ORDER BY m.created_at DESC LIMIT ? OFFSET ?`
  ).bind(size, offset).all()

  return paginated(list.results || [], total, page, size)
}

export async function handleAdminDeleteMessage(request: Request, env: Env): Promise<Response> {
  const admin = await requireAdmin(request, env)
  if (admin instanceof Response) return admin

  const url = new URL(request.url)
  const pathParts = url.pathname.split('/')
  const id = parseInt(pathParts[pathParts.length - 1])

  if (isNaN(id)) return error('无效的ID')

  await env.DB.prepare('DELETE FROM messages WHERE id = ?').bind(id).run()

  return json(null, 0, '删除成功')
}
