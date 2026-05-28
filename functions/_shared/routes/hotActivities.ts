/// <reference types="@cloudflare/workers-types" />
import { json, error } from '../utils/response'
import { requireAdmin } from '../middleware/admin'
import { deleteR2Object, extractR2Key } from '../utils/r2delete'
import type { Env } from '../types'

interface HotActivity {
  id: number
  title: string
  description: string
  color: string
  image_url: string
  link_url: string
  sort_order: number
  is_active: number
  created_at: string
  updated_at: string
}

export async function handleListHotActivities(request: Request, env: Env): Promise<Response> {
  const url = new URL(request.url)
  const all = url.searchParams.get('all')

  let query = 'SELECT * FROM hot_activities'
  if (!all) {
    query += ' WHERE is_active = 1'
  }
  query += ' ORDER BY sort_order ASC, id DESC'

  const { results } = await env.DB.prepare(query).all()
  return json(results)
}

export async function handleAdminListHotActivities(request: Request, env: Env): Promise<Response> {
  const authResult = await requireAdmin(request, env)
  if (authResult instanceof Response) return authResult

  const { results } = await env.DB.prepare(
    'SELECT * FROM hot_activities ORDER BY sort_order ASC, id DESC'
  ).all()
  return json(results)
}

export async function handleAdminCreateHotActivity(request: Request, env: Env): Promise<Response> {
  const authResult = await requireAdmin(request, env)
  if (authResult instanceof Response) return authResult

  const body = await request.json() as any
  const { title, description, color, image_url, link_url, sort_order, is_active } = body

  if (!title) return error('活动标题不能为空', 400)

  const result = await env.DB.prepare(
    'INSERT INTO hot_activities (title, description, color, image_url, link_url, sort_order, is_active) VALUES (?, ?, ?, ?, ?, ?, ?)'
  ).bind(
    title,
    description || '',
    color || '#ff6b35',
    image_url || '',
    link_url || '',
    sort_order || 0,
    is_active !== undefined ? is_active : 1
  ).run()

  return json({ id: result.meta.last_row_id })
}

export async function handleAdminUpdateHotActivity(request: Request, env: Env): Promise<Response> {
  const authResult = await requireAdmin(request, env)
  if (authResult instanceof Response) return authResult

  const url = new URL(request.url)
  const match = url.pathname.match(/\/hot-activities\/(\d+)$/)
  if (!match) return error('无效的活动ID', 400)

  const id = parseInt(match[1])
  const body = await request.json() as any
  const { title, description, color, image_url, link_url, sort_order, is_active } = body

  if (!title) return error('活动标题不能为空', 400)

  const existing = await env.DB.prepare('SELECT id, image_url FROM hot_activities WHERE id = ?').bind(id).first() as { id: number; image_url: string } | null
  if (!existing) return error('活动不存在', 404)

  if (image_url !== undefined && existing.image_url && existing.image_url !== image_url) {
    const oldKey = extractR2Key(existing.image_url, env.IMAGE_DOMAIN)
    if (oldKey) {
      await deleteR2Object(env, oldKey)
    }
  }

  await env.DB.prepare(
    'UPDATE hot_activities SET title = ?, description = ?, color = ?, image_url = ?, link_url = ?, sort_order = ?, is_active = ?, updated_at = datetime(\'now\') WHERE id = ?'
  ).bind(
    title,
    description || '',
    color || '#ff6b35',
    image_url || '',
    link_url || '',
    sort_order || 0,
    is_active !== undefined ? is_active : 1,
    id
  ).run()

  return json({ success: true })
}

export async function handleAdminDeleteHotActivity(request: Request, env: Env): Promise<Response> {
  const authResult = await requireAdmin(request, env)
  if (authResult instanceof Response) return authResult

  const url = new URL(request.url)
  const match = url.pathname.match(/\/hot-activities\/(\d+)$/)
  if (!match) return error('无效的活动ID', 400)

  const id = parseInt(match[1])

  const existing = await env.DB.prepare('SELECT id, image_url FROM hot_activities WHERE id = ?').bind(id).first() as { id: number; image_url: string } | null
  if (!existing) return error('活动不存在', 404)

  if (existing.image_url) {
    const key = extractR2Key(existing.image_url, env.IMAGE_DOMAIN)
    if (key) await deleteR2Object(env, key)
  }

  await env.DB.prepare('DELETE FROM hot_activities WHERE id = ?').bind(id).run()

  return json({ success: true })
}
