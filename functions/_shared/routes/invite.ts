/// <reference types="@cloudflare/workers-types" />
import { json, error } from '../utils/response'
import { getAuthUser } from '../middleware/auth'
import type { Env } from '../types'

function generateInviteCode(): string {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'
  let result = ''
  for (let i = 0; i < 8; i++) {
    result += chars.charAt(Math.floor(Math.random() * chars.length))
  }
  return result
}

export async function handleGetInviteCode(request: Request, env: Env): Promise<Response> {
  const payload = await getAuthUser(request, env)
  if (!payload) return error('未登录', 401, 401)

  const user = await env.DB.prepare('SELECT id, invite_code, points FROM users WHERE id = ?').bind(payload.sub).first() as { id: number; invite_code: string; points: number } | null
  if (!user) return error('用户不存在', 404)

  if (!user.invite_code) {
    const code = generateInviteCode()
    await env.DB.prepare('UPDATE users SET invite_code = ?, updated_at = datetime(\'now\') WHERE id = ?').bind(code, payload.sub).run()
    return json({ invite_code: code, points: user.points, total_invited: 0 })
  }

  const invitedCount = await env.DB.prepare('SELECT COUNT(*) as count FROM invitations WHERE inviter_id = ?').bind(payload.sub).first() as { count: number } | null

  return json({ invite_code: user.invite_code, points: user.points, total_invited: invitedCount?.count || 0 })
}

export async function handleMyInvitations(request: Request, env: Env): Promise<Response> {
  const payload = await getAuthUser(request, env)
  if (!payload) return error('未登录', 401, 401)

  const results = await env.DB.prepare(
    `SELECT i.*, u1.username as inviter_name, u2.username as invitee_name
     FROM invitations i
     LEFT JOIN users u1 ON i.inviter_id = u1.id
     LEFT JOIN users u2 ON i.invitee_id = u2.id
     WHERE i.inviter_id = ?
     ORDER BY i.created_at DESC`
  ).bind(payload.sub).all()

  return json(results.results || [])
}

export async function handleUseInviteCode(request: Request, env: Env): Promise<Response> {
  const body = await request.json() as { invite_code: string }
  if (!body.invite_code) return error('邀请码不能为空', 400)

  const inviter = await env.DB.prepare('SELECT id FROM users WHERE invite_code = ?').bind(body.invite_code.toUpperCase()).first() as { id: number } | null
  if (!inviter) return error('邀请码不存在', 404)

  return json({ inviter_id: inviter.id })
}
