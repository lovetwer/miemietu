/// <reference types="@cloudflare/workers-types" />
import { json, error, paginated, notFound, forbidden } from '../utils/response'
import { getAuthUser } from '../middleware/auth'
import type { Env, Feedback } from '../types'

export async function handleListFeedback(request: Request, env: Env): Promise<Response> {
  const url = new URL(request.url)
  const pathParts = url.pathname.split('/')
  const yangmaoId = parseInt(pathParts[4])

  if (isNaN(yangmaoId)) return error('无效的羊毛ID')

  const page = Math.max(1, parseInt(url.searchParams.get('page') || '1'))
  const size = Math.min(50, Math.max(1, parseInt(url.searchParams.get('size') || '20')))
  const offset = (page - 1) * size

  const countResult = await env.DB.prepare(
    'SELECT COUNT(*) as total FROM feedback WHERE yangmao_id = ? AND status = 1'
  ).bind(yangmaoId).first() as { total: number }

  const total = countResult?.total || 0

  const list = await env.DB.prepare(
    `SELECT f.*, u.username, u.avatar
     FROM feedback f
     LEFT JOIN users u ON f.user_id = u.id
     WHERE f.yangmao_id = ? AND f.status = 1
     ORDER BY f.created_at DESC
     LIMIT ? OFFSET ?`
  ).bind(yangmaoId, size, offset).all()

  return paginated(list.results || [], total, page, size)
}

export async function handleCreateFeedback(request: Request, env: Env): Promise<Response> {
  const payload = await getAuthUser(request, env)
  if (!payload) return error('未登录', 401, 401)

  const url = new URL(request.url)
  const pathParts = url.pathname.split('/')
  const yangmaoId = parseInt(pathParts[4])

  if (isNaN(yangmaoId)) return error('无效的羊毛ID')

  const body = await request.json() as { content?: string; rating?: number }
  const { content, rating } = body

  if (!content || content.trim().length === 0) return error('反馈内容不能为空')

  const yangmao = await env.DB.prepare('SELECT id FROM yangmao WHERE id = ?').bind(yangmaoId).first()
  if (!yangmao) return notFound('羊毛信息不存在')

  const result = await env.DB.prepare(
    'INSERT INTO feedback (yangmao_id, user_id, content, rating) VALUES (?, ?, ?, ?)'
  ).bind(yangmaoId, payload.sub, content, rating || 5).run()

  const feedback = await env.DB.prepare(
    `SELECT f.*, u.username, u.avatar
     FROM feedback f LEFT JOIN users u ON f.user_id = u.id
     WHERE f.id = ?`
  ).bind(result.meta.last_row_id).first()

  return json(feedback, 0, '反馈提交成功')
}

export async function handleDeleteFeedback(request: Request, env: Env): Promise<Response> {
  const payload = await getAuthUser(request, env)
  if (!payload) return error('未登录', 401, 401)

  const url = new URL(request.url)
  const pathParts = url.pathname.split('/')
  const id = parseInt(pathParts[pathParts.length - 1])

  const feedback = await env.DB.prepare('SELECT * FROM feedback WHERE id = ?').bind(id).first() as Feedback | null
  if (!feedback) return notFound()

  if (feedback.user_id !== payload.sub && payload.role !== 'admin') return forbidden()

  await env.DB.prepare('UPDATE feedback SET status = 0 WHERE id = ?').bind(id).run()

  return json(null, 0, '删除成功')
}
