import type { ApiResponse, PaginatedResponse } from '../types'

const headers = {
  'Content-Type': 'application/json',
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type, Authorization',
}

export function json<T>(data: T, code = 0, message = 'ok', status = 200): Response {
  const body: ApiResponse<T> = { code, message, data }
  return new Response(JSON.stringify(body), { status, headers })
}

export function paginated<T>(list: T[], total: number, page: number, size: number): Response {
  const body: PaginatedResponse<T> = {
    code: 0,
    message: 'ok',
    data: { list, total, page, size },
  }
  return new Response(JSON.stringify(body), { status: 200, headers })
}

export function error(message: string, code = 1, status = 400): Response {
  return json(null, code, message, status)
}

export function unauthorized(message = '未登录或 token 已过期'): Response {
  return error(message, 401, 401)
}

export function forbidden(message = '无权限访问'): Response {
  return error(message, 403, 403)
}

export function notFound(message = '资源不存在'): Response {
  return error(message, 404, 404)
}

export function cors(): Response {
  return new Response(null, {
    status: 204,
    headers: {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type, Authorization',
      'Access-Control-Max-Age': '86400',
    },
  })
}

export async function safeJson<T>(request: Request): Promise<T | null> {
  try {
    return await request.json() as T
  } catch {
    return null
  }
}
