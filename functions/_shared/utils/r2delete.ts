/// <reference types="@cloudflare/workers-types" />
import type { Env } from '../types'

export async function deleteR2Object(env: Env, key: string): Promise<boolean> {
  try {
    await env.BUCKET.delete(key)
    return true
  } catch {
    return false
  }
}

export function extractR2Key(imageUrl: string, imageDomain: string): string | null {
  if (!imageUrl) return null
  try {
    const url = new URL(imageUrl)
    if (url.hostname === imageDomain || url.hostname.endsWith('.r2.cloudflarestorage.com')) {
      return url.pathname.replace(/^\//, '')
    }
  } catch {
    if (imageUrl.startsWith(`https://${imageDomain}/`)) {
      return imageUrl.replace(`https://${imageDomain}/`, '')
    }
  }
  return null
}
