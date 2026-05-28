import { SignJWT, jwtVerify } from 'jose'
import type { JwtPayload } from '../types'

const ALGORITHM = 'HS256'
const EXPIRATION = '7d'

export async function signJwt(payload: Omit<JwtPayload, 'exp'>, secret: string): Promise<string> {
  const key = new TextEncoder().encode(secret)
  return new SignJWT({ ...payload, sub: String(payload.sub) })
    .setProtectedHeader({ alg: ALGORITHM })
    .setIssuedAt()
    .setExpirationTime(EXPIRATION)
    .sign(key)
}

export async function verifyJwt(token: string, secret: string): Promise<JwtPayload | null> {
  try {
    const key = new TextEncoder().encode(secret)
    const { payload } = await jwtVerify(token, key)
    return payload as unknown as JwtPayload
  } catch {
    return null
  }
}
