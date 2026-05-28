/// <reference types="@cloudflare/workers-types" />
import { json, error, paginated, notFound, forbidden } from '../utils/response'
import { getAuthUser } from '../middleware/auth'
import { deleteR2Object, extractR2Key } from '../utils/r2delete'
import type { Env, Yangmao } from '../types'

export async function handleListYangmao(request: Request, env: Env): Promise<Response> {
  const url = new URL(request.url)
  const page = Math.max(1, parseInt(url.searchParams.get('page') || '1'))
  const size = Math.min(50, Math.max(1, parseInt(url.searchParams.get('size') || '20')))
  const category = url.searchParams.get('category') || ''
  const keyword = url.searchParams.get('keyword') || ''
  const sort = url.searchParams.get('sort') || 'newest'
  const status = 'approved'

  let where = 'WHERE y.status = ?'
  const params: (string | number)[] = [status]

  if (category) {
    where += ' AND y.category = ?'
    params.push(category)
  }
  if (keyword) {
    where += ' AND (y.title LIKE ? OR y.content LIKE ?)'
    params.push(`%${keyword}%`, `%${keyword}%`)
  }

  const orderBy = sort === 'hotest' ? 'y.views DESC' : 'y.created_at DESC'

  const countResult = await env.DB.prepare(
    `SELECT COUNT(*) as total FROM yangmao y ${where}`
  ).bind(...params).first() as { total: number }

  const total = countResult?.total || 0
  const offset = (page - 1) * size

  const list = await env.DB.prepare(
    `SELECT y.*, u.username as author_name, u.avatar as author_avatar
     FROM yangmao y
     LEFT JOIN users u ON y.author_id = u.id
     ${where}
     ORDER BY ${orderBy}
     LIMIT ? OFFSET ?`
  ).bind(...params, size, offset).all()

  return paginated(list.results || [], total, page, size)
}

export async function handleGetYangmao(request: Request, env: Env): Promise<Response> {
  const url = new URL(request.url)
  const pathParts = url.pathname.split('/')
  const id = parseInt(pathParts[pathParts.length - 1])

  if (isNaN(id)) return error('无效的ID')

  const item = await env.DB.prepare(
    `SELECT y.*, u.username as author_name, u.avatar as author_avatar
     FROM yangmao y
     LEFT JOIN users u ON y.author_id = u.id
     WHERE y.id = ?`
  ).bind(id).first()

  if (!item) return notFound()

  await env.DB.prepare('UPDATE yangmao SET views = views + 1 WHERE id = ?').bind(id).run()

  const feedbacks = await env.DB.prepare(
    `SELECT f.*, u.username, u.avatar
     FROM feedback f
     LEFT JOIN users u ON f.user_id = u.id
     WHERE f.yangmao_id = ? AND f.status = 1
     ORDER BY f.created_at DESC
     LIMIT 50`
  ).bind(id).all()

  return json({ ...item, feedbacks: feedbacks.results || [] })
}

export async function handleCreateYangmao(request: Request, env: Env): Promise<Response> {
  const payload = await getAuthUser(request, env)
  if (!payload) return error('未登录', 401, 401)

  const body = await request.json() as {
    title?: string; earnings?: string; category?: string;
    content?: string; cover_image?: string; source_url?: string;
    difficulty?: string;
  }

  const { title, earnings, category, content, cover_image, source_url, difficulty } = body

  if (!title) return error('标题不能为空')
  if (!earnings) return error('预期收益不能为空')
  if (!category) return error('分类不能为空')
  if (!content) return error('内容不能为空')

  const result = await env.DB.prepare(
    `INSERT INTO yangmao (title, earnings, category, content, cover_image, source_url, difficulty, author_id)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?)`
  ).bind(
    title, earnings, category, content,
    cover_image || '', source_url || '',
    difficulty || 'easy', payload.sub
  ).run()

  const item = await env.DB.prepare('SELECT * FROM yangmao WHERE id = ?')
    .bind(result.meta.last_row_id).first()

  return json(item, 0, '提交成功，等待审核')
}

export async function handleUpdateYangmao(request: Request, env: Env): Promise<Response> {
  const payload = await getAuthUser(request, env)
  if (!payload) return error('未登录', 401, 401)

  const url = new URL(request.url)
  const pathParts = url.pathname.split('/')
  const id = parseInt(pathParts[pathParts.length - 1])

  const item = await env.DB.prepare('SELECT * FROM yangmao WHERE id = ?').bind(id).first() as Yangmao | null
  if (!item) return notFound()

  if (item.author_id !== payload.sub && payload.role !== 'admin') return forbidden()
  if (item.status === 'approved' && payload.role !== 'admin') return error('已审核通过的内容不能编辑')

  const body = await request.json() as Record<string, string>
  const allowed = ['title', 'earnings', 'category', 'content', 'cover_image', 'source_url', 'difficulty']
  const updates: string[] = []
  const values: string[] = []

  for (const key of allowed) {
    if (body[key] !== undefined) {
      if (key === 'cover_image' && item.cover_image && item.cover_image !== body[key]) {
        const oldKey = extractR2Key(item.cover_image, env.IMAGE_DOMAIN)
        if (oldKey) {
          await deleteR2Object(env, oldKey)
        }
      }
      updates.push(`${key} = ?`)
      values.push(body[key])
    }
  }

  if (updates.length === 0) return error('没有需要更新的字段')

  if (item.status === 'rejected') {
    updates.push("status = 'pending'")
    updates.push("reject_reason = ''")
  }

  updates.push("updated_at = datetime('now')")
  values.push(String(id))

  await env.DB.prepare(
    `UPDATE yangmao SET ${updates.join(', ')} WHERE id = ?`
  ).bind(...values).run()

  const updated = await env.DB.prepare('SELECT * FROM yangmao WHERE id = ?').bind(id).first()
  return json(updated)
}

export async function handleDeleteYangmao(request: Request, env: Env): Promise<Response> {
  const payload = await getAuthUser(request, env)
  if (!payload) return error('未登录', 401, 401)

  const url = new URL(request.url)
  const pathParts = url.pathname.split('/')
  const id = parseInt(pathParts[pathParts.length - 1])

  const item = await env.DB.prepare('SELECT * FROM yangmao WHERE id = ?').bind(id).first() as Yangmao | null
  if (!item) return notFound()

  if (item.author_id !== payload.sub && payload.role !== 'admin') return forbidden()
  if (payload.role !== 'admin' && !['pending', 'rejected'].includes(item.status)) {
    return error('只能删除待审核或被驳回的内容')
  }

  if (item.cover_image) {
    const key = extractR2Key(item.cover_image, env.IMAGE_DOMAIN)
    if (key) await deleteR2Object(env, key)
  }

  await env.DB.prepare('DELETE FROM feedback WHERE yangmao_id = ?').bind(id).run()
  await env.DB.prepare('DELETE FROM yangmao WHERE id = ?').bind(id).run()

  return json(null, 0, '删除成功')
}
