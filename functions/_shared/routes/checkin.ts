/// <reference types="@cloudflare/workers-types" />
import { json, error } from '../utils/response'
import { getAuthUser } from '../middleware/auth'
import type { Env } from '../types'

// POST /api/v1/checkin
export async function handleCheckin(request: Request, env: Env): Promise<Response> {
  const payload = await getAuthUser(request, env)
  if (!payload) return error('未登录', 401, 401)

  const userId = payload.sub
  const today = new Date().toISOString().slice(0, 10)

  // 检查今天是否已签到
  const existing = await env.DB.prepare(
    'SELECT id FROM check_ins WHERE user_id = ? AND checkin_date = ?'
  ).bind(userId, today).first()

  if (existing) {
    return error('今天已经签到过了')
  }

  // 查询昨天是否签到
  const yesterday = new Date(Date.now() - 86400000).toISOString().slice(0, 10)
  const yesterdayRecord = await env.DB.prepare(
    'SELECT id FROM check_ins WHERE user_id = ? AND checkin_date = ?'
  ).bind(userId, yesterday).first()

  // 计算连续签到天数（不包括今天）
  let streak = 0
  let checkDate = new Date(Date.now() - 86400000) // 从昨天开始
  while (true) {
    const dateStr = checkDate.toISOString().slice(0, 10)
    const record = await env.DB.prepare(
      'SELECT id FROM check_ins WHERE user_id = ? AND checkin_date = ?'
    ).bind(userId, dateStr).first()
    if (!record) break
    streak++
    checkDate = new Date(checkDate.getTime() - 86400000)
  }
  // 今天的签到使连续天数+1
  streak++

  // 插入签到记录
  await env.DB.prepare(
    'INSERT INTO check_ins (user_id, checkin_date) VALUES (?, ?)'
  ).bind(userId, today).run()

  // 计算获得的积分
  let pointsEarned = 1 // 基础积分
  let bonus30 = 0
  let bonus365 = 0

  // 连续签到30天以上，每次额外加30积分
  if (streak >= 30) {
    bonus30 = 30
    pointsEarned += bonus30
  }

  // 连续签到达到365天，一次性加300积分
  if (streak === 365) {
    bonus365 = 300
    pointsEarned += bonus365
  }

  // 更新用户积分
  await env.DB.prepare(
    'UPDATE users SET points = points + ? WHERE id = ?'
  ).bind(pointsEarned, userId).run()

  // 获取更新后的总积分
  const userResult = await env.DB.prepare(
    'SELECT points FROM users WHERE id = ?'
  ).bind(userId).first() as { points: number } | null

  return json({
    streak,
    checkedIn: true,
    pointsEarned,
    totalPoints: userResult?.points || 0,
    bonus30: bonus30 > 0,
    bonus365: bonus365 > 0,
  }, 0, '签到成功')
}

// GET /api/v1/checkin/status
export async function handleGetCheckinStatus(request: Request, env: Env): Promise<Response> {
  const payload = await getAuthUser(request, env)
  if (!payload) return error('未登录', 401, 401)

  const userId = payload.sub
  const today = new Date().toISOString().slice(0, 10)

  const existing = await env.DB.prepare(
    'SELECT id FROM check_ins WHERE user_id = ? AND checkin_date = ?'
  ).bind(userId, today).first()

  // 计算连续签到天数（不包括今天）
  let streak = 0
  if (existing) {
    let checkDate = new Date(Date.now() - 86400000) // 从昨天开始
    while (true) {
      const dateStr = checkDate.toISOString().slice(0, 10)
      const record = await env.DB.prepare(
        'SELECT id FROM check_ins WHERE user_id = ? AND checkin_date = ?'
      ).bind(userId, dateStr).first()
      if (!record) break
      streak++
      checkDate = new Date(checkDate.getTime() - 86400000)
    }
    // 今天的签到使连续天数+1
    streak++
  }

  // 获取总签到天数
  const totalResult = await env.DB.prepare(
    'SELECT COUNT(*) as total FROM check_ins WHERE user_id = ?'
  ).bind(userId).first() as { total: number }

  // 获取用户积分
  const userResult = await env.DB.prepare(
    'SELECT points FROM users WHERE id = ?'
  ).bind(userId).first() as { points: number } | null

  return json({
    checkedIn: !!existing,
    streak,
    total: totalResult?.total || 0,
    points: userResult?.points || 0,
  })
}

// GET /api/v1/checkin/calendar?year=2026&month=5
export async function handleGetCheckinCalendar(request: Request, env: Env): Promise<Response> {
  const payload = await getAuthUser(request, env)
  if (!payload) return error('未登录', 401, 401)

  const userId = payload.sub
  const url = new URL(request.url)
  const now = new Date()
  const year = parseInt(url.searchParams.get('year') || `${now.getFullYear()}`)
  const month = parseInt(url.searchParams.get('month') || `${now.getMonth() + 1}`)

  // 月份的第一天和最后一天
  const startDate = `${year}-${String(month).padStart(2, '0')}-01`
  const lastDay = new Date(year, month, 0).getDate()
  const endDate = `${year}-${String(month).padStart(2, '0')}-${String(lastDay).padStart(2, '0')}`

  // 查询该月所有签到记录
  const records = await env.DB.prepare(
    'SELECT checkin_date FROM check_ins WHERE user_id = ? AND checkin_date >= ? AND checkin_date <= ? ORDER BY checkin_date ASC'
  ).bind(userId, startDate, endDate).all()

  const checkedDates = (records.results || []).map((r: any) => (r as any).checkin_date)

  return json({
    year,
    month,
    checkedDates,
  })
}

// POST /api/v1/points/redeem
export async function handleRedeemPoints(request: Request, env: Env): Promise<Response> {
  const payload = await getAuthUser(request, env)
  if (!payload) return error('未登录', 401, 401)

  const userId = payload.sub

  // 读取请求体
  let body: any = {}
  try {
    body = await request.json()
  } catch {}

  const points = parseInt(body.points) || 0

  if (points <= 0) {
    return error('兑换积分必须大于0')
  }

  if (points % 1000 !== 0) {
    return error('兑换积分必须是1000的倍数')
  }

  // 查询用户当前积分
  const userResult = await env.DB.prepare(
    'SELECT points FROM users WHERE id = ?'
  ).bind(userId).first() as { points: number } | null

  const currentPoints = userResult?.points || 0

  if (currentPoints < points) {
    return error('积分不足')
  }

  // 计算红包金额
  const yuan = points / 1000

  // 扣除积分
  await env.DB.prepare(
    'UPDATE users SET points = points - ? WHERE id = ?'
  ).bind(points, userId).run()

  // 记录兑换历史（如果表存在）
  try {
    await env.DB.prepare(
      'INSERT INTO points_redeem_history (user_id, points, yuan, created_at) VALUES (?, ?, ?, datetime("now"))'
    ).bind(userId, points, yuan).run()
  } catch {
    // 表可能不存在，忽略
  }

  // 获取更新后的积分
  const updatedUser = await env.DB.prepare(
    'SELECT points FROM users WHERE id = ?'
  ).bind(userId).first() as { points: number } | null

  return json({
    redeemedPoints: points,
    yuan,
    remainingPoints: updatedUser?.points || 0,
  }, 0, `成功兑换${yuan}元红包`)
}
