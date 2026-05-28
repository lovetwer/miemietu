/// <reference types="@cloudflare/workers-types" />
import { json, error, unauthorized } from '../utils/response'
import { signJwt } from '../utils/jwt'
import { hashPassword, verifyPassword } from '../utils/password'
import { getAuthUser } from '../middleware/auth'
import { deleteR2Object, extractR2Key } from '../utils/r2delete'
import type { Env, User } from '../types'

function validateEmail(email: string): boolean {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)
}

function generateInviteCode(): string {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'
  let result = ''
  for (let i = 0; i < 8; i++) {
    result += chars.charAt(Math.floor(Math.random() * chars.length))
  }
  return result
}

export async function handleRegister(request: Request, env: Env): Promise<Response> {
  const body = await request.json() as { username?: string; email?: string; password?: string; invite_code?: string }
  const { username, email, password, invite_code } = body

  if (!username || username.length < 2) return error('用户名至少2个字符')
  if (email && !validateEmail(email)) return error('邮箱格式不正确')
  if (!password || password.length < 6) return error('密码至少6位')

  const existingUser = await env.DB.prepare(
    'SELECT id FROM users WHERE username = ?'
  ).bind(username).first()

  if (existingUser) return error('用户名已被注册')

  if (email) {
    const existingEmail = await env.DB.prepare(
      'SELECT id FROM users WHERE email = ?'
    ).bind(email).first()
    if (existingEmail) return error('邮箱已被注册')
  }

  let inviterId: number | null = null
  if (invite_code) {
    const inviter = await env.DB.prepare('SELECT id FROM users WHERE invite_code = ?').bind(invite_code.toUpperCase()).first() as { id: number } | null
    if (inviter) {
      inviterId = inviter.id
    }
  }

  const hashed = await hashPassword(password)
  const userInviteCode = generateInviteCode()
  const result = await env.DB.prepare(
    'INSERT INTO users (username, email, password, invite_code) VALUES (?, ?, ?, ?)'
  ).bind(username, email, hashed, userInviteCode).run()

  const userId = result.meta.last_row_id as number
  const token = await signJwt({ sub: userId, username, role: 'user' }, env.JWT_SECRET)

  if (inviterId) {
    await env.DB.prepare(
      'INSERT INTO invitations (inviter_id, invitee_id, invite_code, points_reward) VALUES (?, ?, ?, ?)'
    ).bind(inviterId, userId, invite_code?.toUpperCase() || '', 100).run()

    await env.DB.prepare(
      'UPDATE users SET points = points + 100, updated_at = datetime(\'now\') WHERE id = ?'
    ).bind(inviterId).run()
  }

  return json({
    token,
    user: { id: userId, username, email, avatar: '', role: 'user', points: 0, invite_code: userInviteCode },
  })
}

export async function handleLogin(request: Request, env: Env): Promise<Response> {
  const body = await request.json() as { email?: string; username?: string; password?: string }
  const { email, username, password } = body

  if (!password) return error('请输入密码')
  if (!email && !username) return error('请输入邮箱或用户名')

  // Rate limit: check recent failed attempts for this IP
  const ip = request.headers.get('CF-Connecting-IP') || 'unknown'
  try {
    const oneMinuteAgo = new Date(Date.now() - 60000).toISOString()
    const attempts = await env.DB.prepare(
      'SELECT COUNT(*) as count FROM login_attempts WHERE ip = ? AND created_at > ? AND success = 0'
    ).bind(ip, oneMinuteAgo).first() as { count: number } | null
    if (attempts && attempts.count >= 5) {
      return error('登录尝试过于频繁，请1分钟后再试', 1, 429)
    }
  } catch {}

  let user: User | null = null
  if (email) {
    user = await env.DB.prepare('SELECT * FROM users WHERE email = ?').bind(email).first() as User | null
  } else if (username) {
    user = await env.DB.prepare('SELECT * FROM users WHERE username = ?').bind(username).first() as User | null
  }

  if (!user) {
    await env.DB.prepare('INSERT INTO login_attempts (ip, success) VALUES (?, 0)').bind(ip).run().catch(() => {})
    return error('账号或密码错误', 1, 401)
  }
  if (user.status === 0) return error('账号已被封禁', 1, 403)

  const valid = await verifyPassword(password, user.password)
  if (!valid) {
    await env.DB.prepare('INSERT INTO login_attempts (ip, success) VALUES (?, 0)').bind(ip).run().catch(() => {})
    return error('账号或密码错误', 1, 401)
  }

  await env.DB.prepare('INSERT INTO login_attempts (ip, success) VALUES (?, 1)').bind(ip).run().catch(() => {})

  const token = await signJwt({ sub: user.id, username: user.username, role: user.role }, env.JWT_SECRET)

  return json({
    token,
    user: {
      id: user.id,
      username: user.username,
      email: user.email,
      avatar: user.avatar,
      role: user.role,
    },
  })
}

export async function handleMe(request: Request, env: Env): Promise<Response> {
  const payload = await getAuthUser(request, env)
  if (!payload) return unauthorized()

  const userId = Number(payload.sub)
  const user = await env.DB.prepare(
    'SELECT id, username, email, avatar, role, status, points, invite_code, created_at FROM users WHERE id = ?'
  ).bind(userId).first()

  if (!user) return error('用户不存在', 1, 404)
  return json(user)
}

export async function handleUpdateProfile(request: Request, env: Env): Promise<Response> {
  const payload = await getAuthUser(request, env)
  if (!payload) return unauthorized()

  const userId = Number(payload.sub)
  const body = await request.json() as { avatar?: string; username?: string; email?: string }
  const updates: string[] = []
  const values: (string | number)[] = []

  if (body.avatar !== undefined) {
    const currentUser = await env.DB.prepare('SELECT avatar FROM users WHERE id = ?').bind(userId).first() as { avatar: string } | null
    if (currentUser?.avatar && currentUser.avatar !== body.avatar) {
      const oldKey = extractR2Key(currentUser.avatar, env.IMAGE_DOMAIN)
      if (oldKey) {
        await deleteR2Object(env, oldKey)
      }
    }
    updates.push('avatar = ?')
    values.push(body.avatar)
  }
  if (body.username !== undefined) {
    if (body.username.length < 2) return error('用户名至少2个字符')
    const existing = await env.DB.prepare('SELECT id FROM users WHERE username = ? AND id != ?')
      .bind(body.username, userId).first()
    if (existing) return error('该用户名已被使用')
    updates.push('username = ?')
    values.push(body.username)
  }
  if (body.email !== undefined) {
    if (!validateEmail(body.email)) return error('邮箱格式不正确')
    const existing = await env.DB.prepare('SELECT id FROM users WHERE email = ? AND id != ?')
      .bind(body.email, userId).first()
    if (existing) return error('该邮箱已被使用')
    updates.push('email = ?')
    values.push(body.email)
  }

  if (updates.length === 0) return error('没有需要更新的字段')

  updates.push("updated_at = datetime('now')")
  values.push(userId)

  await env.DB.prepare(
    `UPDATE users SET ${updates.join(', ')} WHERE id = ?`
  ).bind(...values).run()

  const user = await env.DB.prepare(
    'SELECT id, username, email, avatar, role, status, points, invite_code, created_at FROM users WHERE id = ?'
  ).bind(userId).first()

  return json(user)
}
