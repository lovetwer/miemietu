/// <reference types="@cloudflare/workers-types" />
import { cors, notFound } from '../_shared/utils/response'
import { hashPassword } from '../_shared/utils/password'
import { handleRegister, handleLogin, handleMe, handleUpdateProfile } from '../_shared/routes/auth'
import { handleListYangmao, handleGetYangmao, handleCreateYangmao, handleUpdateYangmao, handleDeleteYangmao } from '../_shared/routes/yangmao'
import { handleListFeedback, handleCreateFeedback, handleDeleteFeedback } from '../_shared/routes/feedback'
import {
  handleAdminDashboard, handleAdminListYangmao, handleAdminApproveYangmao,
  handleAdminRejectYangmao, handleAdminDeleteYangmao, handleAdminListUsers,
  handleAdminBanUser, handleAdminUpdateRole,
  handleAdminCreateGuide, handleAdminUpdateGuide, handleAdminDeleteGuide,
} from '../_shared/routes/admin'
import { handleUpload, handleUploadByUrl } from '../_shared/routes/upload'
import {
  handleListHotActivities, handleAdminListHotActivities,
  handleAdminCreateHotActivity, handleAdminUpdateHotActivity, handleAdminDeleteHotActivity,
} from '../_shared/routes/hotActivities'
import {
  handleListPddInvites, handleCreatePddInvite, handleDeletePddInvite,
  handleCopyPddInvite, handleMyPddInvites,
} from '../_shared/routes/pddInvites'
import { handleCheckin, handleGetCheckinStatus, handleGetCheckinCalendar, handleRedeemPoints } from '../_shared/routes/checkin'
import { handleGetInviteCode, handleMyInvitations, handleUseInviteCode } from '../_shared/routes/invite'
import {
  handleCreateUserFeedback, handleAdminListFeedbacks,
  handleAdminReplyFeedback, handleAdminDeleteFeedback,
} from '../_shared/routes/feedbacks'
import {
  handleListMessages, handleReadMessage, handleReadAllMessages,
  handleDeleteMessage, handleAdminSendMessage, handleAdminListMessages,
  handleAdminDeleteMessage,
} from '../_shared/routes/messages'
import { handleDeviceLogin } from '../_shared/routes/device'
import { handleRecordVisitor, handleGetVisitorStats, handleGetVisitorList } from '../_shared/routes/visitors'
import { handleAdminUploadApk, handleAdminApkPresign, handleAdminApkConfirm, handleAdminListAppVersions, handleAdminDeleteAppVersion, handleGetLatestAppVersion } from '../_shared/routes/app'
import {
  handleListMutualHelps, handleGetMutualHelp, handleCreateMutualHelp, handleDeleteMutualHelp,
  handleSubmitProof, handleApproveProof, handleRejectProof, handleGetMyMutualHelps,
  handlePendingProofsCount,
} from '../_shared/routes/mutualHelps'
import type { Env } from '../_shared/types'

let dbInitialized = false

async function initDatabase(env: Env) {
  if (dbInitialized) return
  try {
    const stmts = [
      `CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        email TEXT DEFAULT '',
        password TEXT NOT NULL,
        avatar TEXT DEFAULT '',
        role TEXT DEFAULT 'user',
        status INTEGER DEFAULT 1,
        points INTEGER DEFAULT 0,
        invite_code TEXT DEFAULT '',
        created_at TEXT DEFAULT (datetime('now')),
        updated_at TEXT DEFAULT (datetime('now'))
      )`,
      `CREATE TABLE IF NOT EXISTS yangmao (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        earnings TEXT NOT NULL,
        category TEXT NOT NULL,
        cover_image TEXT DEFAULT '',
        content TEXT NOT NULL,
        source_url TEXT DEFAULT '',
        difficulty TEXT DEFAULT 'easy',
        status TEXT DEFAULT 'pending',
        reject_reason TEXT DEFAULT '',
        views INTEGER DEFAULT 0,
        author_id INTEGER NOT NULL,
        approved_by INTEGER DEFAULT NULL,
        created_at TEXT DEFAULT (datetime('now')),
        updated_at TEXT DEFAULT (datetime('now')),
        expired_at TEXT DEFAULT NULL,
        FOREIGN KEY (author_id) REFERENCES users(id),
        FOREIGN KEY (approved_by) REFERENCES users(id)
      )`,
      `CREATE TABLE IF NOT EXISTS feedback (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        yangmao_id INTEGER NOT NULL,
        user_id INTEGER NOT NULL,
        content TEXT NOT NULL,
        rating INTEGER DEFAULT 5,
        status INTEGER DEFAULT 1,
        created_at TEXT DEFAULT (datetime('now')),
        FOREIGN KEY (yangmao_id) REFERENCES yangmao(id),
        FOREIGN KEY (user_id) REFERENCES users(id)
      )`,
      `CREATE TABLE IF NOT EXISTS categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT UNIQUE NOT NULL,
        sort_order INTEGER DEFAULT 0,
        icon TEXT DEFAULT ''
      )`,
      `CREATE TABLE IF NOT EXISTS hot_activities (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT DEFAULT '',
        color TEXT DEFAULT '#ff6b35',
        image_url TEXT DEFAULT '',
        link_url TEXT DEFAULT '',
        sort_order INTEGER DEFAULT 0,
        is_active INTEGER DEFAULT 1,
        created_at TEXT DEFAULT (datetime('now')),
        updated_at TEXT DEFAULT (datetime('now'))
      )`,
      `CREATE INDEX IF NOT EXISTS idx_yangmao_status ON yangmao(status)`,
      `CREATE INDEX IF NOT EXISTS idx_yangmao_category ON yangmao(category)`,
      `CREATE INDEX IF NOT EXISTS idx_yangmao_author ON yangmao(author_id)`,
      `CREATE INDEX IF NOT EXISTS idx_yangmao_created ON yangmao(created_at)`,
      `CREATE INDEX IF NOT EXISTS idx_feedback_yangmao ON feedback(yangmao_id)`,
      `CREATE INDEX IF NOT EXISTS idx_feedback_user ON feedback(user_id)`,
      `CREATE TABLE IF NOT EXISTS pdd_invites (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        invite_code TEXT NOT NULL,
        activity TEXT DEFAULT '百亿补贴组队',
        description TEXT DEFAULT '',
        status INTEGER DEFAULT 1,
        views INTEGER DEFAULT 0,
        copies INTEGER DEFAULT 0,
        created_at TEXT DEFAULT (datetime('now')),
        updated_at TEXT DEFAULT (datetime('now')),
        FOREIGN KEY (user_id) REFERENCES users(id)
      )`,
      `CREATE INDEX IF NOT EXISTS idx_pdd_invites_user ON pdd_invites(user_id)`,
      `CREATE INDEX IF NOT EXISTS idx_pdd_invites_status ON pdd_invites(status)`,
      `CREATE INDEX IF NOT EXISTS idx_pdd_invites_created ON pdd_invites(created_at)`,
      `CREATE TABLE IF NOT EXISTS check_ins (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        checkin_date TEXT NOT NULL DEFAULT (date('now')),
        created_at TEXT DEFAULT (datetime('now')),
        FOREIGN KEY (user_id) REFERENCES users(id),
        UNIQUE(user_id, checkin_date)
      )`,
      `CREATE INDEX IF NOT EXISTS idx_check_ins_user ON check_ins(user_id)`,
      `CREATE INDEX IF NOT EXISTS idx_check_ins_date ON check_ins(checkin_date)`,
      `CREATE TABLE IF NOT EXISTS invitations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        inviter_id INTEGER NOT NULL,
        invitee_id INTEGER NOT NULL,
        invite_code TEXT NOT NULL,
        points_reward INTEGER DEFAULT 100,
        created_at TEXT DEFAULT (datetime('now')),
        FOREIGN KEY (inviter_id) REFERENCES users(id),
        FOREIGN KEY (invitee_id) REFERENCES users(id),
        UNIQUE(invitee_id)
      )`,
      `CREATE INDEX IF NOT EXISTS idx_invitations_inviter ON invitations(inviter_id)`,
      `CREATE INDEX IF NOT EXISTS idx_invitations_invitee ON invitations(invitee_id)`,
      `CREATE TABLE IF NOT EXISTS feedbacks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        type TEXT NOT NULL,
        content TEXT NOT NULL,
        contact TEXT DEFAULT '',
        status INTEGER DEFAULT 0,
        reply TEXT DEFAULT '',
        created_at TEXT DEFAULT (datetime('now')),
        updated_at TEXT DEFAULT (datetime('now')),
        FOREIGN KEY (user_id) REFERENCES users(id)
      )`,
      `CREATE INDEX IF NOT EXISTS idx_feedbacks_user ON feedbacks(user_id)`,
      `CREATE INDEX IF NOT EXISTS idx_feedbacks_status ON feedbacks(status)`,
      `CREATE INDEX IF NOT EXISTS idx_feedbacks_created ON feedbacks(created_at)`,
      `CREATE TABLE IF NOT EXISTS messages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        type TEXT NOT NULL DEFAULT 'system',
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        is_read INTEGER DEFAULT 0,
        created_at TEXT DEFAULT (datetime('now')),
        FOREIGN KEY (user_id) REFERENCES users(id)
      )`,
      `CREATE INDEX IF NOT EXISTS idx_messages_user ON messages(user_id)`,
      `CREATE INDEX IF NOT EXISTS idx_messages_read ON messages(is_read)`,
      `CREATE INDEX IF NOT EXISTS idx_messages_created ON messages(created_at)`,
      `CREATE TABLE IF NOT EXISTS device_bindings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        device_id TEXT UNIQUE NOT NULL,
        user_id INTEGER NOT NULL,
        platform TEXT DEFAULT '',
        user_agent TEXT DEFAULT '',
        created_at TEXT DEFAULT (datetime('now')),
        last_login_at TEXT DEFAULT (datetime('now')),
        FOREIGN KEY (user_id) REFERENCES users(id)
      )`,
      `CREATE INDEX IF NOT EXISTS idx_device_bindings_device ON device_bindings(device_id)`,
      `CREATE INDEX IF NOT EXISTS idx_device_bindings_user ON device_bindings(user_id)`,
      `CREATE TABLE IF NOT EXISTS upload_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        created_at TEXT DEFAULT (datetime('now')),
        FOREIGN KEY (user_id) REFERENCES users(id)
      )`,
      `CREATE INDEX IF NOT EXISTS idx_upload_logs_user ON upload_logs(user_id)`,
      `CREATE INDEX IF NOT EXISTS idx_upload_logs_created ON upload_logs(created_at)`,
      `CREATE TABLE IF NOT EXISTS app_versions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        version_name TEXT NOT NULL,
        version_code INTEGER NOT NULL,
        apk_url TEXT NOT NULL,
        apk_key TEXT NOT NULL,
        apk_size INTEGER DEFAULT 0,
        changelog TEXT DEFAULT '',
        force_update INTEGER DEFAULT 0,
        downloads INTEGER DEFAULT 0,
        status INTEGER DEFAULT 1,
        created_at TEXT DEFAULT (datetime('now')),
        updated_at TEXT DEFAULT (datetime('now'))
      )`,
      `CREATE INDEX IF NOT EXISTS idx_app_versions_code ON app_versions(version_code DESC)`,
      `CREATE TABLE IF NOT EXISTS visitors (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ip TEXT DEFAULT '',
        user_agent TEXT DEFAULT '',
        url TEXT DEFAULT '',
        user_id INTEGER,
        created_at TEXT DEFAULT (datetime('now')),
        FOREIGN KEY (user_id) REFERENCES users(id)
      )`,
      `CREATE INDEX IF NOT EXISTS idx_visitors_ip ON visitors(ip)`,
      `CREATE INDEX IF NOT EXISTS idx_visitors_created ON visitors(created_at DESC)`,
      `CREATE INDEX IF NOT EXISTS idx_visitors_user ON visitors(user_id)`,
      `CREATE TABLE IF NOT EXISTS mutual_helps (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        platform TEXT NOT NULL,
        title TEXT NOT NULL,
        link_url TEXT NOT NULL,
        description TEXT DEFAULT '',
        reward_points INTEGER DEFAULT 0,
        max_proofs INTEGER DEFAULT 1,
        status TEXT DEFAULT 'open',
        views INTEGER DEFAULT 0,
        created_at TEXT DEFAULT (datetime('now')),
        updated_at TEXT DEFAULT (datetime('now')),
        FOREIGN KEY (user_id) REFERENCES users(id)
      )`,
      `CREATE INDEX IF NOT EXISTS idx_mutual_helps_user ON mutual_helps(user_id)`,
      `CREATE INDEX IF NOT EXISTS idx_mutual_helps_platform ON mutual_helps(platform)`,
      `CREATE INDEX IF NOT EXISTS idx_mutual_helps_status ON mutual_helps(status)`,
      `CREATE INDEX IF NOT EXISTS idx_mutual_helps_created ON mutual_helps(created_at DESC)`,
      `CREATE TABLE IF NOT EXISTS mutual_help_proofs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        help_id INTEGER NOT NULL,
        user_id INTEGER NOT NULL,
        proof_image TEXT DEFAULT '',
        description TEXT DEFAULT '',
        status TEXT DEFAULT 'pending',
        reviewed_at TEXT,
        created_at TEXT DEFAULT (datetime('now')),
        FOREIGN KEY (help_id) REFERENCES mutual_helps(id),
        FOREIGN KEY (user_id) REFERENCES users(id)
      )`,
      `CREATE INDEX IF NOT EXISTS idx_mutual_help_proofs_help ON mutual_help_proofs(help_id)`,
      `CREATE INDEX IF NOT EXISTS idx_mutual_help_proofs_user ON mutual_help_proofs(user_id)`,
      `CREATE INDEX IF NOT EXISTS idx_mutual_help_proofs_status ON mutual_help_proofs(status)`,
    ]

    for (const sql of stmts) {
      await env.DB.prepare(sql).run()
    }

    try {
      await env.DB.prepare('ALTER TABLE users ADD COLUMN points INTEGER DEFAULT 0').run()
    } catch {
      // Column already exists
    }
    try {
      await env.DB.prepare('ALTER TABLE users ADD COLUMN invite_code TEXT DEFAULT \'\'').run()
    } catch {
      // Column already exists
    }

    const existing = await env.DB.prepare('SELECT COUNT(*) as count FROM users').first()
    if (existing && (existing as any).count === 0) {
      const adminHash = await hashPassword('11e522a9626df8fb')
      await env.DB.prepare('INSERT INTO users (username, email, password, role) VALUES (?, ?, ?, ?)').bind('admin', 'admin@miemietu.com', adminHash, 'admin').run()
      await env.DB.prepare('INSERT OR IGNORE INTO categories (name, sort_order, icon) VALUES (?, ?, ?)').bind('金融薅毛', 1, '💰').run()
      await env.DB.prepare('INSERT OR IGNORE INTO categories (name, sort_order, icon) VALUES (?, ?, ?)').bind('电商优惠', 2, '🛒').run()
      await env.DB.prepare('INSERT OR IGNORE INTO categories (name, sort_order, icon) VALUES (?, ?, ?)').bind('话费流量', 3, '📱').run()
      await env.DB.prepare('INSERT OR IGNORE INTO categories (name, sort_order, icon) VALUES (?, ?, ?)').bind('会员权益', 4, '👑').run()
      await env.DB.prepare('INSERT OR IGNORE INTO categories (name, sort_order, icon) VALUES (?, ?, ?)').bind('其他', 5, '📋').run()
      await env.DB.prepare('INSERT OR IGNORE INTO categories (name, sort_order, icon) VALUES (?, ?, ?)').bind('攻略', 6, '📖').run()
    }
    dbInitialized = true
  } catch (e) {
    console.error('Database init error:', e)
  }
}

type RouteHandler = (request: Request, env: Env) => Promise<Response>

interface Route {
  method: string
  pattern: RegExp
  handler: RouteHandler
}

const routes: Route[] = [
  { method: 'POST', pattern: /^\/api\/v1\/auth\/register$/, handler: handleRegister },
  { method: 'POST', pattern: /^\/api\/v1\/auth\/login$/, handler: handleLogin },
  { method: 'GET', pattern: /^\/api\/v1\/auth\/me$/, handler: handleMe },
  { method: 'PUT', pattern: /^\/api\/v1\/auth\/profile$/, handler: handleUpdateProfile },
  { method: 'POST', pattern: /^\/api\/v1\/auth\/device$/, handler: handleDeviceLogin },

  { method: 'GET', pattern: /^\/api\/v1\/yangmao$/, handler: handleListYangmao },
  { method: 'GET', pattern: /^\/api\/v1\/yangmao\/(\d+)$/, handler: handleGetYangmao },
  { method: 'POST', pattern: /^\/api\/v1\/yangmao$/, handler: handleCreateYangmao },
  { method: 'PUT', pattern: /^\/api\/v1\/yangmao\/(\d+)$/, handler: handleUpdateYangmao },
  { method: 'DELETE', pattern: /^\/api\/v1\/yangmao\/(\d+)$/, handler: handleDeleteYangmao },

  { method: 'GET', pattern: /^\/api\/v1\/yangmao\/(\d+)\/feedback$/, handler: handleListFeedback },
  { method: 'POST', pattern: /^\/api\/v1\/yangmao\/(\d+)\/feedback$/, handler: handleCreateFeedback },
  { method: 'DELETE', pattern: /^\/api\/v1\/feedback\/(\d+)$/, handler: handleDeleteFeedback },

  { method: 'POST', pattern: /^\/api\/v1\/upload$/, handler: handleUpload },
  { method: 'POST', pattern: /^\/api\/v1\/upload\/url$/, handler: handleUploadByUrl },

  { method: 'GET', pattern: /^\/api\/v1\/hot-activities$/, handler: handleListHotActivities },
  { method: 'GET', pattern: /^\/api\/v1\/admin\/hot-activities$/, handler: handleAdminListHotActivities },
  { method: 'POST', pattern: /^\/api\/v1\/admin\/hot-activities$/, handler: handleAdminCreateHotActivity },
  { method: 'PUT', pattern: /^\/api\/v1\/admin\/hot-activities\/(\d+)$/, handler: handleAdminUpdateHotActivity },
  { method: 'DELETE', pattern: /^\/api\/v1\/admin\/hot-activities\/(\d+)$/, handler: handleAdminDeleteHotActivity },

  { method: 'GET', pattern: /^\/api\/v1\/pdd-invites$/, handler: handleListPddInvites },
  { method: 'POST', pattern: /^\/api\/v1\/pdd-invites$/, handler: handleCreatePddInvite },
  { method: 'DELETE', pattern: /^\/api\/v1\/pdd-invites\/(\d+)$/, handler: handleDeletePddInvite },
  { method: 'POST', pattern: /^\/api\/v1\/pdd-invites\/(\d+)\/copy$/, handler: handleCopyPddInvite },
  { method: 'GET', pattern: /^\/api\/v1\/pdd-invites\/my$/, handler: handleMyPddInvites },

  { method: 'POST', pattern: /^\/api\/v1\/checkin$/, handler: handleCheckin },
  { method: 'GET', pattern: /^\/api\/v1\/checkin\/status$/, handler: handleGetCheckinStatus },
  { method: 'GET', pattern: /^\/api\/v1\/checkin\/calendar$/, handler: handleGetCheckinCalendar },
  { method: 'POST', pattern: /^\/api\/v1\/points\/redeem$/, handler: handleRedeemPoints },

  { method: 'GET', pattern: /^\/api\/v1\/invite\/my-code$/, handler: handleGetInviteCode },
  { method: 'GET', pattern: /^\/api\/v1\/invite\/my-list$/, handler: handleMyInvitations },
  { method: 'POST', pattern: /^\/api\/v1\/invite\/use$/, handler: handleUseInviteCode },

  { method: 'POST', pattern: /^\/api\/v1\/feedbacks$/, handler: handleCreateUserFeedback },
  { method: 'GET', pattern: /^\/api\/v1\/admin\/feedbacks$/, handler: handleAdminListFeedbacks },
  { method: 'POST', pattern: /^\/api\/v1\/admin\/feedbacks\/(\d+)\/reply$/, handler: handleAdminReplyFeedback },
  { method: 'DELETE', pattern: /^\/api\/v1\/admin\/feedbacks\/(\d+)$/, handler: handleAdminDeleteFeedback },

  { method: 'GET', pattern: /^\/api\/v1\/messages$/, handler: handleListMessages },
  { method: 'POST', pattern: /^\/api\/v1\/messages\/(\d+)\/read$/, handler: handleReadMessage },
  { method: 'POST', pattern: /^\/api\/v1\/messages\/read-all$/, handler: handleReadAllMessages },
  { method: 'DELETE', pattern: /^\/api\/v1\/messages\/(\d+)$/, handler: handleDeleteMessage },
  { method: 'POST', pattern: /^\/api\/v1\/admin\/messages$/, handler: handleAdminSendMessage },
  { method: 'GET', pattern: /^\/api\/v1\/admin\/messages$/, handler: handleAdminListMessages },
  { method: 'DELETE', pattern: /^\/api\/v1\/admin\/messages\/(\d+)$/, handler: handleAdminDeleteMessage },

  { method: 'GET', pattern: /^\/api\/v1\/admin\/dashboard$/, handler: handleAdminDashboard },
  { method: 'GET', pattern: /^\/api\/v1\/admin\/yangmao$/, handler: handleAdminListYangmao },
  { method: 'PUT', pattern: /^\/api\/v1\/admin\/yangmao\/(\d+)\/approve$/, handler: handleAdminApproveYangmao },
  { method: 'PUT', pattern: /^\/api\/v1\/admin\/yangmao\/(\d+)\/reject$/, handler: handleAdminRejectYangmao },
  { method: 'DELETE', pattern: /^\/api\/v1\/admin\/yangmao\/(\d+)$/, handler: handleAdminDeleteYangmao },
  { method: 'GET', pattern: /^\/api\/v1\/admin\/users$/, handler: handleAdminListUsers },
  { method: 'PUT', pattern: /^\/api\/v1\/admin\/users\/(\d+)\/ban$/, handler: handleAdminBanUser },
  { method: 'PUT', pattern: /^\/api\/v1\/admin\/users\/(\d+)\/role$/, handler: handleAdminUpdateRole },
  { method: 'POST', pattern: /^\/api\/v1\/admin\/guides$/, handler: handleAdminCreateGuide },
  { method: 'PUT', pattern: /^\/api\/v1\/admin\/guides\/(\d+)$/, handler: handleAdminUpdateGuide },
  { method: 'DELETE', pattern: /^\/api\/v1\/admin\/guides\/(\d+)$/, handler: handleAdminDeleteGuide },

  { method: 'POST', pattern: /^\/api\/v1\/visitor\/record$/, handler: handleRecordVisitor },
  { method: 'GET', pattern: /^\/api\/v1\/admin\/visitors\/stats$/, handler: handleGetVisitorStats },
  { method: 'GET', pattern: /^\/api\/v1\/admin\/visitors$/, handler: handleGetVisitorList },

  { method: 'POST', pattern: /^\/api\/v1\/admin\/app-version$/, handler: handleAdminUploadApk },
  { method: 'POST', pattern: /^\/api\/v1\/admin\/app-version\/presign$/, handler: handleAdminApkPresign },
  { method: 'POST', pattern: /^\/api\/v1\/admin\/app-version\/confirm$/, handler: handleAdminApkConfirm },
  { method: 'GET', pattern: /^\/api\/v1\/admin\/app-versions$/, handler: handleAdminListAppVersions },
  { method: 'DELETE', pattern: /^\/api\/v1\/admin\/app-version\/(\d+)$/, handler: handleAdminDeleteAppVersion },
  { method: 'GET', pattern: /^\/api\/v1\/app\/latest$/, handler: handleGetLatestAppVersion },

  { method: 'GET', pattern: /^\/api\/v1\/mutual-helps$/, handler: handleListMutualHelps },
  { method: 'GET', pattern: /^\/api\/v1\/mutual-helps\/my$/, handler: handleGetMyMutualHelps },
  { method: 'GET', pattern: /^\/api\/v1\/mutual-helps\/pending-count$/, handler: handlePendingProofsCount },
  { method: 'GET', pattern: /^\/api\/v1\/mutual-helps\/(\d+)$/, handler: handleGetMutualHelp },
  { method: 'POST', pattern: /^\/api\/v1\/mutual-helps$/, handler: handleCreateMutualHelp },
  { method: 'DELETE', pattern: /^\/api\/v1\/mutual-helps\/(\d+)$/, handler: handleDeleteMutualHelp },
  { method: 'POST', pattern: /^\/api\/v1\/mutual-helps\/(\d+)\/proofs$/, handler: handleSubmitProof },
  { method: 'PUT', pattern: /^\/api\/v1\/mutual-helps\/(\d+)\/proofs\/(\d+)\/approve$/, handler: handleApproveProof },
  { method: 'PUT', pattern: /^\/api\/v1\/mutual-helps\/(\d+)\/proofs\/(\d+)\/reject$/, handler: handleRejectProof },
]

export const onRequest: PagesFunction<Env> = async (context) => {
  const { request, env } = context

  if (request.method === 'OPTIONS') return cors()

  await initDatabase(env)

  const ip = request.headers.get('CF-Connecting-IP') ||
             request.headers.get('X-Real-IP') ||
             'unknown'
  const userAgent = request.headers.get('User-Agent') || ''
  const url = new URL(request.url).pathname

  let userId: number | null = null
  try {
    const authHeader = request.headers.get('Authorization')
    if (authHeader && authHeader.startsWith('Bearer ')) {
      const { verifyJwt } = await import('../_shared/utils/jwt')
      const token = authHeader.slice(7)
      const payload = await verifyJwt(token, env.JWT_SECRET)
      if (payload) {
        userId = Number(payload.sub)
      }
    }
  } catch {
    // Ignore auth errors for visitor tracking
  }

  if (request.method !== 'OPTIONS') {
    env.DB.prepare(
      'INSERT INTO visitors (ip, user_agent, url, user_id) VALUES (?, ?, ?, ?)'
    ).bind(ip, userAgent, url, userId).run().catch(() => {})
  }

  const url2 = new URL(request.url)
  const pathname = url2.pathname

  for (const route of routes) {
    if (request.method !== route.method) continue
    const match = pathname.match(route.pattern)
    if (match) {
      return route.handler(request, env)
    }
  }

  return notFound('接口不存在')
}
