/// <reference types="@cloudflare/workers-types" />
import { json, error, paginated, notFound } from '../utils/response'
import { requireAdmin } from '../middleware/admin'
import type { Env, Yangmao } from '../types'

export async function handleAdminDashboard(request: Request, env: Env): Promise<Response> {
  const admin = await requireAdmin(request, env)
  if (admin instanceof Response) return admin

  const today = new Date().toISOString().slice(0, 10)

  const [todayYangmao, pendingCount, totalUsers, todayViews] = await Promise.all([
    env.DB.prepare("SELECT COUNT(*) as count FROM yangmao WHERE date(created_at) = ?").bind(today).first(),
    env.DB.prepare("SELECT COUNT(*) as count FROM yangmao WHERE status = 'pending'").first(),
    env.DB.prepare('SELECT COUNT(*) as count FROM users').first(),
    env.DB.prepare("SELECT COALESCE(SUM(views), 0) as count FROM yangmao WHERE date(created_at) = ?").bind(today).first(),
  ])

  return json({
    today_yangmao: (todayYangmao as { count: number })?.count || 0,
    pending_count: (pendingCount as { count: number })?.count || 0,
    total_users: (totalUsers as { count: number })?.count || 0,
    today_views: (todayViews as { count: number })?.count || 0,
  })
}

export async function handleAdminListYangmao(request: Request, env: Env): Promise<Response> {
  const admin = await requireAdmin(request, env)
  if (admin instanceof Response) return admin

  const url = new URL(request.url)
  const page = Math.max(1, parseInt(url.searchParams.get('page') || '1'))
  const size = Math.min(50, Math.max(1, parseInt(url.searchParams.get('size') || '20')))
  const status = url.searchParams.get('status') || ''
  const keyword = url.searchParams.get('keyword') || ''

  let where = 'WHERE 1=1'
  const params: (string | number)[] = []

  if (status) {
    where += ' AND y.status = ?'
    params.push(status)
  }
  if (keyword) {
    where += ' AND (y.title LIKE ? OR y.content LIKE ?)'
    params.push(`%${keyword}%`, `%${keyword}%`)
  }

  const countResult = await env.DB.prepare(
    `SELECT COUNT(*) as total FROM yangmao y ${where}`
  ).bind(...params).first() as { total: number }

  const total = countResult?.total || 0
  const offset = (page - 1) * size

  const list = await env.DB.prepare(
    `SELECT y.*, u.username as author_name, u.email as author_email
     FROM yangmao y
     LEFT JOIN users u ON y.author_id = u.id
     ${where}
     ORDER BY y.created_at DESC
     LIMIT ? OFFSET ?`
  ).bind(...params, size, offset).all()

  return paginated(list.results || [], total, page, size)
}

export async function handleAdminApproveYangmao(request: Request, env: Env): Promise<Response> {
  const admin = await requireAdmin(request, env)
  if (admin instanceof Response) return admin

  const url = new URL(request.url)
  const pathParts = url.pathname.split('/')
  const id = parseInt(pathParts[pathParts.length - 2])

  const item = await env.DB.prepare('SELECT * FROM yangmao WHERE id = ?').bind(id).first() as Yangmao | null
  if (!item) return notFound()

  await env.DB.prepare(
    "UPDATE yangmao SET status = 'approved', approved_by = ?, updated_at = datetime('now') WHERE id = ?"
  ).bind(admin.sub, id).run()

  // Notify author
  if (item.author_id) {
    await env.DB.prepare(
      `INSERT INTO messages (user_id, type, title, content) VALUES (?, 'system', '内容审核通过', ?)`
    ).bind(item.author_id, `您发布的「${item.title}」已审核通过`).run().catch(() => {})
  }

  return json(null, 0, '审核通过')
}

export async function handleAdminRejectYangmao(request: Request, env: Env): Promise<Response> {
  const admin = await requireAdmin(request, env)
  if (admin instanceof Response) return admin

  const url = new URL(request.url)
  const pathParts = url.pathname.split('/')
  const id = parseInt(pathParts[pathParts.length - 2])

  const body = await request.json() as { reason?: string }
  if (!body.reason) return error('请填写驳回原因')

  const item = await env.DB.prepare('SELECT * FROM yangmao WHERE id = ?').bind(id).first() as Yangmao | null
  if (!item) return notFound()

  await env.DB.prepare(
    "UPDATE yangmao SET status = 'rejected', reject_reason = ?, approved_by = ?, updated_at = datetime('now') WHERE id = ?"
  ).bind(body.reason, admin.sub, id).run()

  // Notify author
  if (item.author_id) {
    await env.DB.prepare(
      `INSERT INTO messages (user_id, type, title, content) VALUES (?, 'system', '内容审核未通过', ?)`
    ).bind(item.author_id, `您发布的「${item.title}」未通过审核，原因：${body.reason}`).run().catch(() => {})
  }

  return json(null, 0, '已驳回')
}

export async function handleAdminDeleteYangmao(request: Request, env: Env): Promise<Response> {
  const admin = await requireAdmin(request, env)
  if (admin instanceof Response) return admin

  const url = new URL(request.url)
  const pathParts = url.pathname.split('/')
  const id = parseInt(pathParts[pathParts.length - 1])

  await env.DB.prepare('DELETE FROM feedback WHERE yangmao_id = ?').bind(id).run()
  await env.DB.prepare('DELETE FROM yangmao WHERE id = ?').bind(id).run()

  return json(null, 0, '删除成功')
}

export async function handleAdminListUsers(request: Request, env: Env): Promise<Response> {
  const admin = await requireAdmin(request, env)
  if (admin instanceof Response) return admin

  const url = new URL(request.url)
  const page = Math.max(1, parseInt(url.searchParams.get('page') || '1'))
  const size = Math.min(50, Math.max(1, parseInt(url.searchParams.get('size') || '20')))
  const keyword = url.searchParams.get('keyword') || ''
  const status = url.searchParams.get('status') || ''

  let where = 'WHERE 1=1'
  const params: (string | number)[] = []

  if (keyword) {
    where += ' AND (username LIKE ? OR email LIKE ?)'
    params.push(`%${keyword}%`, `%${keyword}%`)
  }
  if (status !== '') {
    where += ' AND status = ?'
    params.push(parseInt(status))
  }

  const countResult = await env.DB.prepare(
    `SELECT COUNT(*) as total FROM users ${where}`
  ).bind(...params).first() as { total: number }

  const total = countResult?.total || 0
  const offset = (page - 1) * size

  const list = await env.DB.prepare(
    `SELECT id, username, email, avatar, role, status, created_at
     FROM users ${where}
     ORDER BY created_at DESC
     LIMIT ? OFFSET ?`
  ).bind(...params, size, offset).all()

  return paginated(list.results || [], total, page, size)
}

export async function handleAdminBanUser(request: Request, env: Env): Promise<Response> {
  const admin = await requireAdmin(request, env)
  if (admin instanceof Response) return admin

  const url = new URL(request.url)
  const pathParts = url.pathname.split('/')
  const id = parseInt(pathParts[pathParts.length - 2])

  if (id === admin.sub) return error('不能封禁自己')

  const user = await env.DB.prepare('SELECT * FROM users WHERE id = ?').bind(id).first()
  if (!user) return notFound('用户不存在')

  const newStatus = (user as { status: number }).status === 1 ? 0 : 1
  await env.DB.prepare('UPDATE users SET status = ?, updated_at = datetime(\'now\') WHERE id = ?')
    .bind(newStatus, id).run()

  return json(null, 0, newStatus === 0 ? '已封禁' : '已解封')
}

export async function handleAdminUpdateRole(request: Request, env: Env): Promise<Response> {
  const admin = await requireAdmin(request, env)
  if (admin instanceof Response) return admin

  const url = new URL(request.url)
  const pathParts = url.pathname.split('/')
  const id = parseInt(pathParts[pathParts.length - 2])

  if (id === admin.sub) return error('不能修改自己的角色')

  const body = await request.json() as { role?: string }
  if (!body.role || !['user', 'admin'].includes(body.role)) return error('无效的角色')

  await env.DB.prepare('UPDATE users SET role = ?, updated_at = datetime(\'now\') WHERE id = ?')
    .bind(body.role, id).run()

  return json(null, 0, '角色已更新')
}

// 管理员发布攻略
export async function handleAdminCreateGuide(request: Request, env: Env): Promise<Response> {
  const admin = await requireAdmin(request, env)
  if (admin instanceof Response) return admin

  const body = await request.json() as {
    title?: string; earnings?: string; content?: string;
    cover_image?: string; source_url?: string; difficulty?: string;
  }

  const { title, earnings, content, cover_image, source_url, difficulty } = body

  if (!title) return error('标题不能为空')
  if (!earnings) return error('预期收益不能为空')
  if (!content) return error('内容不能为空')

  const result = await env.DB.prepare(
    `INSERT INTO yangmao (title, earnings, category, content, cover_image, source_url, difficulty, author_id, status, approved_by)
     VALUES (?, ?, '攻略', ?, ?, ?, ?, ?, 'approved', ?)`
  ).bind(
    title,
    earnings,
    content,
    cover_image || '',
    source_url || '',
    difficulty || 'easy',
    admin.sub,
    admin.sub
  ).run()

  const item = await env.DB.prepare('SELECT * FROM yangmao WHERE id = ?')
    .bind(result.meta.last_row_id).first() as any

  return json(item, 0, '发布成功')
}

// 管理员更新攻略
export async function handleAdminUpdateGuide(request: Request, env: Env): Promise<Response> {
  const admin = await requireAdmin(request, env)
  if (admin instanceof Response) return admin

  const url = new URL(request.url)
  const pathParts = url.pathname.split('/')
  const id = parseInt(pathParts[pathParts.length - 2])

  const item = await env.DB.prepare('SELECT * FROM yangmao WHERE id = ? AND category = ?').bind(id, '攻略').first() as any
  if (!item) return notFound('攻略不存在')

  const body = await request.json() as Record<string, string>
  const allowed = ['title', 'earnings', 'content', 'cover_image', 'source_url', 'difficulty']
  const updates: string[] = []
  const values: string[] = []

  for (const key of allowed) {
    if (body[key] !== undefined) {
      updates.push(`${key} = ?`)
      values.push(body[key])
    }
  }

  if (updates.length === 0) return error('没有需要更新的字段')

  updates.push("updated_at = datetime('now')")
  values.push(String(id))

  await env.DB.prepare(
    `UPDATE yangmao SET ${updates.join(', ')} WHERE id = ?`
  ).bind(...values).run()

  const updated = await env.DB.prepare('SELECT * FROM yangmao WHERE id = ?').bind(id).first()
  return json(updated)
}

// 管理员删除攻略
export async function handleAdminDeleteGuide(request: Request, env: Env): Promise<Response> {
  const admin = await requireAdmin(request, env)
  if (admin instanceof Response) return admin

  const url = new URL(request.url)
  const pathParts = url.pathname.split('/')
  const id = parseInt(pathParts[pathParts.length - 1])

  const item = await env.DB.prepare('SELECT * FROM yangmao WHERE id = ? AND category = ?').bind(id, '攻略').first() as any
  if (!item) return notFound('攻略不存在')

  await env.DB.prepare('DELETE FROM feedback WHERE yangmao_id = ?').bind(id).run()
  await env.DB.prepare('DELETE FROM yangmao WHERE id = ?').bind(id).run()

  return json(null, 0, '删除成功')
}
