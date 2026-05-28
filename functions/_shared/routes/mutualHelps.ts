/// <reference types="@cloudflare/workers-types" />
import { json, error, paginated, notFound, forbidden } from '../utils/response'
import { getAuthUser } from '../middleware/auth'
import type { Env } from '../types'

export async function handleListMutualHelps(request: Request, env: Env): Promise<Response> {
  const url = new URL(request.url)
  const page = Math.max(1, parseInt(url.searchParams.get('page') || '1'))
  const size = Math.min(50, Math.max(1, parseInt(url.searchParams.get('size') || '20')))
  const platform = url.searchParams.get('platform') || ''
  const status = url.searchParams.get('status') || 'open'

  let where = 'WHERE m.status = ?'
  const params: (string | number)[] = [status]

  if (platform) {
    where += ' AND m.platform = ?'
    params.push(platform)
  }

  const countResult = await env.DB.prepare(
    `SELECT COUNT(*) as total FROM mutual_helps m ${where}`
  ).bind(...params).first() as { total: number }

  const total = countResult?.total || 0
  const offset = (page - 1) * size

  const list = await env.DB.prepare(
    `SELECT m.*, u.username as author_name, u.avatar as author_avatar,
            (SELECT COUNT(*) FROM mutual_help_proofs p WHERE p.help_id = m.id AND p.status = 'approved') as completed_proofs
     FROM mutual_helps m
     LEFT JOIN users u ON m.user_id = u.id
     ${where}
     ORDER BY m.created_at DESC
     LIMIT ? OFFSET ?`
  ).bind(...params, size, offset).all()

  return paginated(list.results || [], total, page, size)
}

export async function handleGetMutualHelp(request: Request, env: Env): Promise<Response> {
  const url = new URL(request.url)
  const pathParts = url.pathname.split('/')
  const id = parseInt(pathParts[pathParts.length - 1])

  if (isNaN(id)) return error('无效的ID')

  const item = await env.DB.prepare(
    `SELECT m.*, u.username as author_name, u.avatar as author_avatar
     FROM mutual_helps m
     LEFT JOIN users u ON m.user_id = u.id
     WHERE m.id = ?`
  ).bind(id).first()

  if (!item) return notFound()

  await env.DB.prepare('UPDATE mutual_helps SET views = views + 1 WHERE id = ?').bind(id).run()

  const proofs = await env.DB.prepare(
    `SELECT p.*, u.username, u.avatar
     FROM mutual_help_proofs p
     LEFT JOIN users u ON p.user_id = u.id
     WHERE p.help_id = ?
     ORDER BY p.created_at DESC`
  ).bind(id).all()

  return json({ ...item, proofs: proofs.results || [] })
}

export async function handleCreateMutualHelp(request: Request, env: Env): Promise<Response> {
  const payload = await getAuthUser(request, env)
  if (!payload) return error('未登录', 401, 401)

  const body = await request.json() as {
    platform?: string; title?: string; link_url?: string;
    description?: string; reward_points?: number; max_proofs?: number;
  }

  const { platform, title, link_url, description, reward_points, max_proofs } = body

  if (!title?.trim()) return error('标题不能为空')
  if (!link_url?.trim()) return error('互助链接不能为空')
  if (!platform?.trim()) return error('请选择平台')

  const reward = Math.max(0, Math.floor(reward_points || 0))
  const maxP = Math.max(1, Math.floor(max_proofs || 1))

  if (reward > 0) {
    const user = await env.DB.prepare('SELECT points FROM users WHERE id = ?').bind(payload.sub).first() as { points: number } | null
    if (!user || user.points < reward) {
      return error(`积分不足，当前积分: ${user?.points || 0}，需要: ${reward}`)
    }
    await env.DB.prepare('UPDATE users SET points = points - ? WHERE id = ?').bind(reward, payload.sub).run()
  }

  const result = await env.DB.prepare(
    `INSERT INTO mutual_helps (user_id, platform, title, link_url, description, reward_points, max_proofs)
     VALUES (?, ?, ?, ?, ?, ?, ?)`
  ).bind(payload.sub, platform.trim(), title.trim(), link_url.trim(), description || '', reward, maxP).run()

  const item = await env.DB.prepare(
    `SELECT m.*, u.username as author_name, u.avatar as author_avatar
     FROM mutual_helps m LEFT JOIN users u ON m.user_id = u.id WHERE m.id = ?`
  ).bind(result.meta.last_row_id).first()

  return json(item, 0, reward > 0 ? `发布成功，已扣除 ${reward} 积分` : '发布成功')
}

export async function handleDeleteMutualHelp(request: Request, env: Env): Promise<Response> {
  const payload = await getAuthUser(request, env)
  if (!payload) return error('未登录', 401, 401)

  const url = new URL(request.url)
  const pathParts = url.pathname.split('/')
  const id = parseInt(pathParts[pathParts.length - 1])

  if (isNaN(id)) return error('无效的ID')

  const item = await env.DB.prepare('SELECT * FROM mutual_helps WHERE id = ?').bind(id).first() as any
  if (!item) return notFound()

  if (item.user_id !== Number(payload.sub) && payload.role !== 'admin') return forbidden()

  // Return reward points if any
  if (item.reward_points > 0 && item.status === 'open') {
    await env.DB.prepare('UPDATE users SET points = points + ? WHERE id = ?').bind(item.reward_points, item.user_id).run()
  }

  await env.DB.prepare('DELETE FROM mutual_help_proofs WHERE help_id = ?').bind(id).run()
  await env.DB.prepare('DELETE FROM mutual_helps WHERE id = ?').bind(id).run()

  return json(null, 0, '删除成功')
}

export async function handleSubmitProof(request: Request, env: Env): Promise<Response> {
  const payload = await getAuthUser(request, env)
  if (!payload) return error('未登录', 401, 401)

  const url = new URL(request.url)
  const pathParts = url.pathname.split('/')
  const helpId = parseInt(pathParts[pathParts.length - 2])

  if (isNaN(helpId)) return error('无效的ID')

  const help = await env.DB.prepare('SELECT * FROM mutual_helps WHERE id = ?').bind(helpId).first() as any
  if (!help) return notFound()
  if (help.status !== 'open') return error('该互助已结束')
  if (help.user_id === Number(payload.sub)) return error('不能对自己的互助提交证据')

  const existing = await env.DB.prepare(
    'SELECT id FROM mutual_help_proofs WHERE help_id = ? AND user_id = ? AND status != ?'
  ).bind(helpId, payload.sub, 'rejected').first()
  if (existing) return error('您已提交过证据，请等待审核')

  const body = await request.json() as { proof_image?: string; description?: string }

  await env.DB.prepare(
    `INSERT INTO mutual_help_proofs (help_id, user_id, proof_image, description)
     VALUES (?, ?, ?, ?)`
  ).bind(helpId, payload.sub, body.proof_image || '', body.description || '').run()

  // Notify help owner of new proof submission
  await env.DB.prepare(
    `INSERT INTO messages (user_id, type, title, content) VALUES (?, 'system', '收到新的互助证据', ?)`
  ).bind(help.user_id, `您的互助「${help.title}」收到新的完成证据，请前往审核`).run().catch(() => {})

  return json(null, 0, '证据已提交，等待发布者审核')
}

export async function handleApproveProof(request: Request, env: Env): Promise<Response> {
  const payload = await getAuthUser(request, env)
  if (!payload) return error('未登录', 401, 401)

  const url = new URL(request.url)
  const pathParts = url.pathname.split('/')
  const proofId = parseInt(pathParts[pathParts.length - 2])
  const helpId = parseInt(pathParts[pathParts.length - 4])

  if (isNaN(proofId) || isNaN(helpId)) return error('无效的ID')

  const help = await env.DB.prepare('SELECT * FROM mutual_helps WHERE id = ?').bind(helpId).first() as any
  if (!help) return notFound()
  if (help.user_id !== Number(payload.sub) && payload.role !== 'admin') return forbidden()

  const proof = await env.DB.prepare('SELECT * FROM mutual_help_proofs WHERE id = ? AND help_id = ?').bind(proofId, helpId).first() as any
  if (!proof) return notFound()
  if (proof.status !== 'pending') return error('该证据已处理')

  await env.DB.prepare(
    "UPDATE mutual_help_proofs SET status = 'approved', reviewed_at = datetime('now') WHERE id = ?"
  ).bind(proofId).run()

  // Award points to proof submitter
  if (help.reward_points > 0) {
    await env.DB.prepare('UPDATE users SET points = points + ? WHERE id = ?').bind(help.reward_points, proof.user_id).run()
  }

  // Send notification (always, regardless of reward)
  const rewardMsg = help.reward_points > 0 ? `，获得 ${help.reward_points} 积分` : ''
  await env.DB.prepare(
    `INSERT INTO messages (user_id, type, title, content) VALUES (?, 'system', '互助审核通过', ?)`
  ).bind(proof.user_id, `您提交的互助「${help.title}」证据已通过审核${rewardMsg}`).run().catch(() => {})

  // Check if all proofs fulfilled
  const approvedCount = await env.DB.prepare(
    "SELECT COUNT(*) as cnt FROM mutual_help_proofs WHERE help_id = ? AND status = 'approved'"
  ).bind(helpId).first() as { cnt: number }

  if (approvedCount.cnt >= help.max_proofs) {
    await env.DB.prepare("UPDATE mutual_helps SET status = 'completed', updated_at = datetime('now') WHERE id = ?").bind(helpId).run()
  }

  return json(null, 0, '审核通过')
}

export async function handleRejectProof(request: Request, env: Env): Promise<Response> {
  const payload = await getAuthUser(request, env)
  if (!payload) return error('未登录', 401, 401)

  const url = new URL(request.url)
  const pathParts = url.pathname.split('/')
  const proofId = parseInt(pathParts[pathParts.length - 2])
  const helpId = parseInt(pathParts[pathParts.length - 4])

  if (isNaN(proofId) || isNaN(helpId)) return error('无效的ID')

  const help = await env.DB.prepare('SELECT * FROM mutual_helps WHERE id = ?').bind(helpId).first() as any
  if (!help) return notFound()
  if (help.user_id !== Number(payload.sub) && payload.role !== 'admin') return forbidden()

  const proof = await env.DB.prepare('SELECT * FROM mutual_help_proofs WHERE id = ? AND help_id = ?').bind(proofId, helpId).first() as any
  if (!proof) return notFound()
  if (proof.status !== 'pending') return error('该证据已处理')

  await env.DB.prepare(
    "UPDATE mutual_help_proofs SET status = 'rejected', reviewed_at = datetime('now') WHERE id = ?"
  ).bind(proofId).run()

  // Notify proof submitter of rejection
  await env.DB.prepare(
    `INSERT INTO messages (user_id, type, title, content) VALUES (?, 'system', '互助证据未通过', ?)`
  ).bind(proof.user_id, `您提交的互助「${help.title}」证据未通过审核`).run().catch(() => {})

  return json(null, 0, '已拒绝')
}

export async function handleGetMyMutualHelps(request: Request, env: Env): Promise<Response> {
  const payload = await getAuthUser(request, env)
  if (!payload) return error('未登录', 401, 401)

  const list = await env.DB.prepare(
    `SELECT m.*, (SELECT COUNT(*) FROM mutual_help_proofs p WHERE p.help_id = m.id AND p.status = 'approved') as completed_proofs
     FROM mutual_helps m WHERE m.user_id = ? ORDER BY m.created_at DESC LIMIT 20`
  ).bind(payload.sub).all()

  return json(list.results || [])
}

export async function handlePendingProofsCount(request: Request, env: Env): Promise<Response> {
  const payload = await getAuthUser(request, env)
  if (!payload) return json({ count: 0 })

  const result = await env.DB.prepare(
    `SELECT COUNT(*) as count FROM mutual_help_proofs p
     INNER JOIN mutual_helps m ON p.help_id = m.id
     WHERE m.user_id = ? AND p.status = 'pending'`
  ).bind(payload.sub).first() as { count: number }

  return json({ count: result?.count || 0 })
}
