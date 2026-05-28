/// <reference types="@cloudflare/workers-types" />
import { requireAuth } from './auth'
import { forbidden } from '../utils/response'
import type { Env, JwtPayload } from '../types'

export async function requireAdmin(request: Request, env: Env): Promise<JwtPayload | Response> {
  const result = await requireAuth(request, env)
  if (result instanceof Response) return result

  const user = await env.DB.prepare(
    'SELECT role FROM users WHERE id = ?'
  ).bind(result.sub).first() as { role: string } | null

  if (!user || user.role !== 'admin') return forbidden('需要管理员权限')

  result.role = user.role
  return result
}
