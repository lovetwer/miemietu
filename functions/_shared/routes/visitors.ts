/// <reference types="@cloudflare/workers-types" />
import { json, error } from '../utils/response'
import { getAuthUser } from '../middleware/auth'
import type { Env } from '../types'

export async function handleRecordVisitor(request: Request, env: Env): Promise<Response> {
  const ip = request.headers.get('CF-Connecting-IP') || 
             request.headers.get('X-Real-IP') || 
             'unknown'
  const userAgent = request.headers.get('User-Agent') || ''
  const url = new URL(request.url).pathname

  let userId: number | null = null
  const authUser = await getAuthUser(request, env)
  if (authUser) {
    userId = Number(authUser.sub)
  }

  await env.DB.prepare(
    'INSERT INTO visitors (ip, user_agent, url, user_id) VALUES (?, ?, ?, ?)'
  ).bind(ip, userAgent, url, userId).run()

  return json({ success: true })
}

export async function handleGetVisitorStats(request: Request, env: Env): Promise<Response> {
  const authUser = await getAuthUser(request, env)
  if (!authUser || authUser.role !== 'admin') {
    return error('无权限访问', 403, 403)
  }

  const url = new URL(request.url)
  const date = url.searchParams.get('date') || new Date().toISOString().split('T')[0]

  const todayVisitors = await env.DB.prepare(
    'SELECT COUNT(DISTINCT ip) as count FROM visitors WHERE date(created_at) = date(?)'
  ).bind(date).first() as { count: number } | null

  const todayNewUsers = await env.DB.prepare(
    'SELECT COUNT(*) as count FROM users WHERE date(created_at) = date(?)'
  ).bind(date).first() as { count: number } | null

  const totalVisitors = await env.DB.prepare(
    'SELECT COUNT(DISTINCT ip) as count FROM visitors'
  ).first() as { count: number } | null

  const topIps = await env.DB.prepare(
    `SELECT ip, COUNT(*) as count, MAX(created_at) as last_visit 
     FROM visitors 
     WHERE date(created_at) = date(?) 
     GROUP BY ip 
     ORDER BY count DESC 
     LIMIT 10`
  ).bind(date).all() as { results: Array<{ ip: string; count: number; last_visit: string }> }

  const hourlyStats = await env.DB.prepare(
    `SELECT strftime('%H', created_at) as hour, COUNT(*) as count 
     FROM visitors 
     WHERE date(created_at) = date(?) 
     GROUP BY hour 
     ORDER BY hour`
  ).bind(date).all() as { results: Array<{ hour: string; count: number }> }

  return json({
    todayVisitors: todayVisitors?.count || 0,
    todayNewUsers: todayNewUsers?.count || 0,
    totalVisitors: totalVisitors?.count || 0,
    topIps: topIps.results || [],
    hourlyStats: hourlyStats.results || [],
  })
}

export async function handleGetVisitorList(request: Request, env: Env): Promise<Response> {
  const authUser = await getAuthUser(request, env)
  if (!authUser || authUser.role !== 'admin') {
    return error('无权限访问', 403, 403)
  }

  const url = new URL(request.url)
  const page = parseInt(url.searchParams.get('page') || '1')
  const size = parseInt(url.searchParams.get('size') || '20')
  const date = url.searchParams.get('date') || new Date().toISOString().split('T')[0]
  const offset = (page - 1) * size

  const total = await env.DB.prepare(
    'SELECT COUNT(*) as count FROM visitors WHERE date(created_at) = date(?)'
  ).bind(date).first() as { count: number } | null

  const list = await env.DB.prepare(
    `SELECT v.id, v.ip, v.user_agent, v.url, v.created_at, v.user_id, u.username 
     FROM visitors v 
     LEFT JOIN users u ON v.user_id = u.id 
     WHERE date(v.created_at) = date(?) 
     ORDER BY v.created_at DESC 
     LIMIT ? OFFSET ?`
  ).bind(date, size, offset).all() as { results: Array<{ 
    id: number
    ip: string
    user_agent: string
    url: string
    created_at: string
    user_id: number | null
    username: string | null
  }> }

  return json({
    list: list.results || [],
    total: total?.count || 0,
    page,
    size,
  })
}
