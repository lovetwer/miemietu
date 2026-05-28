/// <reference types="@cloudflare/workers-types" />
import { json, error, paginated, notFound } from '../utils/response'
import { getAuthUser } from '../middleware/auth'
import { requireAdmin } from '../middleware/admin'
import type { Env } from '../types'

export async function handleCreateUserFeedback(request: Request, env: Env): Promise<Response> {
  const body = await request.json() as {
    type?: string
    content?: string
    contact?: string
  }

  const { type, content, contact } = body

  if (!type) return error('请选择反馈类型')
  if (!content || content.trim().length < 10) return error('反馈内容至少10个字')

  // 获取登录用户（可选）
  let userId: number | null = null
  try {
    const payload = await getAuthUser(request, env)
    if (payload) userId = payload.sub
  } catch {}

  await env.DB.prepare(
    `INSERT INTO feedbacks (user_id, type, content, contact) VALUES (?, ?, ?, ?)`
  ).bind(userId, type, content.trim(), contact || '').run()

  // Notify admins of new feedback
  const admins = await env.DB.prepare('SELECT id FROM users WHERE role = ?').bind('admin').all()
  const typeNames: Record<string, string> = { bug: 'Bug', feature: '功能建议', content: '内容', other: '其他' }
  const typeName = typeNames[type] || type
  for (const admin of (admins.results || []) as { id: number }[]) {
    await env.DB.prepare(
      `INSERT INTO messages (user_id, type, title, content) VALUES (?, 'system', '收到新反馈', ?)`
    ).bind(admin.id, `收到一条${typeName}反馈，请前往后台查看`).run().catch(() => {})
  }

  return json(null, 0, '感谢您的反馈')
}

export async function handleAdminListFeedbacks(request: Request, env: Env): Promise<Response> {
  const admin = await requireAdmin(request, env)
  if (admin instanceof Response) return admin

  const url = new URL(request.url)
  const page = Math.max(1, parseInt(url.searchParams.get('page') || '1'))
  const size = Math.min(50, Math.max(1, parseInt(url.searchParams.get('size') || '20')))
  const status = url.searchParams.get('status')

  let where = 'WHERE 1=1'
  const params: (string | number)[] = []

  if (status !== null && status !== '') {
    where += ' AND f.status = ?'
    params.push(parseInt(status))
  }

  const countResult = await env.DB.prepare(
    `SELECT COUNT(*) as total FROM feedbacks f ${where}`
  ).bind(...params).first() as { total: number }

  const total = countResult?.total || 0
  const offset = (page - 1) * size

  const list = await env.DB.prepare(
    `SELECT f.*, u.username, u.avatar
     FROM feedbacks f
     LEFT JOIN users u ON f.user_id = u.id
     ${where}
     ORDER BY f.created_at DESC
     LIMIT ? OFFSET ?`
  ).bind(...params, size, offset).all()

  return paginated(list.results || [], total, page, size)
}

export async function handleAdminReplyFeedback(request: Request, env: Env): Promise<Response> {
  const admin = await requireAdmin(request, env)
  if (admin instanceof Response) return admin

  const url = new URL(request.url)
  const pathParts = url.pathname.split('/')
  const id = parseInt(pathParts[pathParts.length - 2])

  if (isNaN(id)) return error('无效的ID')

  const body = await request.json() as { reply?: string }
  const { reply } = body

  if (!reply || !reply.trim()) return error('请输入回复内容')

  const item = await env.DB.prepare('SELECT * FROM feedbacks WHERE id = ?').bind(id).first()
  if (!item) return notFound()

  await env.DB.prepare(
    `UPDATE feedbacks SET reply = ?, status = 1, updated_at = datetime('now') WHERE id = ?`
  ).bind(reply.trim(), id).run()

  // Notify feedback author of admin reply
  if (item.user_id) {
    await env.DB.prepare(
      `INSERT INTO messages (user_id, type, title, content) VALUES (?, 'system', '反馈已回复', ?)`
    ).bind(item.user_id, `您的反馈已收到管理员回复：${reply.trim().slice(0, 100)}`).run().catch(() => {})
  }

  return json(null, 0, '回复成功')
}

export async function handleAdminDeleteFeedback(request: Request, env: Env): Promise<Response> {
  const admin = await requireAdmin(request, env)
  if (admin instanceof Response) return admin

  const url = new URL(request.url)
  const pathParts = url.pathname.split('/')
  const id = parseInt(pathParts[pathParts.length - 1])

  if (isNaN(id)) return error('无效的ID')

  await env.DB.prepare('DELETE FROM feedbacks WHERE id = ?').bind(id).run()

  return json(null, 0, '删除成功')
}
