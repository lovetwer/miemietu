/// <reference types="@cloudflare/workers-types" />
import { verifyJwt } from '../utils/jwt'
import { unauthorized } from '../utils/response'
import type { Env, JwtPayload } from '../types'

export async function getAuthUser(request: Request, env: Env): Promise<JwtPayload | null> {
  const authHeader = request.headers.get('Authorization')
  if (!authHeader || !authHeader.startsWith('Bearer ')) return null
  const token = authHeader.slice(7)
  return verifyJwt(token, env.JWT_SECRET)
}

export async function requireAuth(request: Request, env: Env): Promise<JwtPayload | Response> {
  const user = await getAuthUser(request, env)
  if (!user) return unauthorized()
  return user
}
