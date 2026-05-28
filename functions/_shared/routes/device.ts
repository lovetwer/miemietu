import { json, error } from '../utils/response'
import { signJwt } from '../utils/jwt'
import { hashPassword } from '../utils/password'
import type { Env } from '../types'

function generateUsername(): string {
  const prefix = 'user'
  const chars = 'abcdefghijklmnopqrstuvwxyz0123456789'
  let result = prefix
  for (let i = 0; i < 6; i++) {
    result += chars.charAt(Math.floor(Math.random() * chars.length))
  }
  return result
}

function generatePassword(): string {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghjkmnpqrstuvwxyz23456789'
  let result = ''
  for (let i = 0; i < 12; i++) {
    result += chars.charAt(Math.floor(Math.random() * chars.length))
  }
  return result
}

export async function handleDeviceLogin(request: Request, env: Env): Promise<Response> {
  try {
    const body = await request.json() as { device_id?: string; platform?: string; user_agent?: string }
    const { device_id, platform, user_agent } = body

    if (!device_id) return error('缺少设备ID')

    // Check if device already bound
    const binding = await env.DB.prepare(
      'SELECT u.* FROM device_bindings d JOIN users u ON d.user_id = u.id WHERE d.device_id = ?'
    ).bind(device_id).first() as any

    if (binding) {
      // Update last login time
      await env.DB.prepare(
        'UPDATE device_bindings SET last_login_at = datetime("now") WHERE device_id = ?'
      ).bind(device_id).run()

      if (binding.status === 0) return error('账号已被封禁', 1, 403)

      const token = await signJwt({ sub: binding.id, username: binding.username, role: binding.role }, env.JWT_SECRET)

      return json({
        token,
        user: {
          id: binding.id,
          username: binding.username,
          email: binding.email,
          avatar: binding.avatar,
          role: binding.role,
        },
        isNew: false,
      })
    }

    // Create new user
    const username = generateUsername()
    const password = generatePassword()
    const hashed = await hashPassword(password)
    const email = `${device_id}@device.local`

    const result = await env.DB.prepare(
      'INSERT INTO users (username, email, password, invite_code) VALUES (?, ?, ?, ?)'
    ).bind(username, email, hashed, '').run()

    const userId = result.meta.last_row_id as number

    // Bind device
    await env.DB.prepare(
      'INSERT INTO device_bindings (device_id, user_id, platform, user_agent) VALUES (?, ?, ?, ?)'
    ).bind(device_id, userId, platform || '', user_agent || '').run()

    const token = await signJwt({ sub: userId, username, role: 'user' }, env.JWT_SECRET)

    return json({
      token,
      user: {
        id: userId,
        username,
        email: '',
        avatar: '',
        role: 'user',
      },
      isNew: true,
      credentials: { username, password },
    })
  } catch (e: any) {
    console.error('Device login error:', e)
    return error(e.message || '服务器错误')
  }
}
