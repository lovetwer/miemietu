-- 用户表
CREATE TABLE IF NOT EXISTS users (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  username    TEXT UNIQUE NOT NULL,
  email       TEXT UNIQUE NOT NULL,
  password    TEXT NOT NULL,
  avatar      TEXT DEFAULT '',
  role        TEXT DEFAULT 'user' CHECK(role IN ('user', 'admin')),
  status      INTEGER DEFAULT 1,
  points      INTEGER DEFAULT 0,
  invite_code TEXT DEFAULT '',
  created_at  TEXT DEFAULT (datetime('now')),
  updated_at  TEXT DEFAULT (datetime('now'))
);

-- 羊毛/优惠信息表
CREATE TABLE IF NOT EXISTS yangmao (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  title         TEXT NOT NULL,
  earnings      TEXT NOT NULL,
  category      TEXT NOT NULL,
  cover_image   TEXT DEFAULT '',
  content       TEXT NOT NULL,
  source_url    TEXT DEFAULT '',
  difficulty    TEXT DEFAULT 'easy' CHECK(difficulty IN ('easy', 'medium', 'hard')),
  status        TEXT DEFAULT 'pending' CHECK(status IN ('pending', 'approved', 'rejected', 'expired')),
  reject_reason TEXT DEFAULT '',
  views         INTEGER DEFAULT 0,
  author_id     INTEGER NOT NULL,
  approved_by   INTEGER DEFAULT NULL,
  created_at    TEXT DEFAULT (datetime('now')),
  updated_at    TEXT DEFAULT (datetime('now')),
  expired_at    TEXT DEFAULT NULL,
  FOREIGN KEY (author_id) REFERENCES users(id),
  FOREIGN KEY (approved_by) REFERENCES users(id)
);

-- 反馈/评论表
CREATE TABLE IF NOT EXISTS feedback (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  yangmao_id  INTEGER NOT NULL,
  user_id     INTEGER NOT NULL,
  content     TEXT NOT NULL,
  rating      INTEGER DEFAULT 5 CHECK(rating BETWEEN 1 AND 5),
  status      INTEGER DEFAULT 1,
  created_at  TEXT DEFAULT (datetime('now')),
  FOREIGN KEY (yangmao_id) REFERENCES yangmao(id),
  FOREIGN KEY (user_id) REFERENCES users(id)
);

-- 分类表
CREATE TABLE IF NOT EXISTS categories (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  name        TEXT UNIQUE NOT NULL,
  sort_order  INTEGER DEFAULT 0,
  icon        TEXT DEFAULT ''
);

-- 索引
CREATE INDEX IF NOT EXISTS idx_yangmao_status ON yangmao(status);
CREATE INDEX IF NOT EXISTS idx_yangmao_category ON yangmao(category);
CREATE INDEX IF NOT EXISTS idx_yangmao_author ON yangmao(author_id);
CREATE INDEX IF NOT EXISTS idx_yangmao_created ON yangmao(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_feedback_yangmao ON feedback(yangmao_id);
CREATE INDEX IF NOT EXISTS idx_feedback_user ON feedback(user_id);

CREATE TABLE IF NOT EXISTS hot_activities (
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
);
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_username ON users(username);

-- 拼夕夕百亿补贴组队邀请码表
CREATE TABLE IF NOT EXISTS pdd_invites (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id     INTEGER NOT NULL,
  invite_code TEXT NOT NULL,
  activity    TEXT DEFAULT '百亿补贴组队',
  description TEXT DEFAULT '',
  status      INTEGER DEFAULT 1,
  views       INTEGER DEFAULT 0,
  copies      INTEGER DEFAULT 0,
  created_at  TEXT DEFAULT (datetime('now')),
  updated_at  TEXT DEFAULT (datetime('now')),
  FOREIGN KEY (user_id) REFERENCES users(id)
);
CREATE INDEX IF NOT EXISTS idx_pdd_invites_user ON pdd_invites(user_id);
CREATE INDEX IF NOT EXISTS idx_pdd_invites_status ON pdd_invites(status);
CREATE INDEX IF NOT EXISTS idx_pdd_invites_created ON pdd_invites(created_at DESC);

-- 意见反馈表
CREATE TABLE IF NOT EXISTS feedbacks (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id     INTEGER,
  type        TEXT NOT NULL,
  content     TEXT NOT NULL,
  contact     TEXT DEFAULT '',
  status      INTEGER DEFAULT 0,
  reply       TEXT DEFAULT '',
  created_at  TEXT DEFAULT (datetime('now')),
  updated_at  TEXT DEFAULT (datetime('now')),
  FOREIGN KEY (user_id) REFERENCES users(id)
);
CREATE INDEX IF NOT EXISTS idx_feedbacks_user ON feedbacks(user_id);
CREATE INDEX IF NOT EXISTS idx_feedbacks_status ON feedbacks(status);
CREATE INDEX IF NOT EXISTS idx_feedbacks_created ON feedbacks(created_at DESC);

-- 系统消息/通知表
CREATE TABLE IF NOT EXISTS messages (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id     INTEGER,
  type        TEXT NOT NULL DEFAULT 'system',
  title       TEXT NOT NULL,
  content     TEXT NOT NULL,
  is_read     INTEGER DEFAULT 0,
  created_at  TEXT DEFAULT (datetime('now')),
  FOREIGN KEY (user_id) REFERENCES users(id)
);
CREATE INDEX IF NOT EXISTS idx_messages_user ON messages(user_id);
CREATE INDEX IF NOT EXISTS idx_messages_read ON messages(is_read);
CREATE INDEX IF NOT EXISTS idx_messages_created ON messages(created_at DESC);

-- 签到表
CREATE TABLE IF NOT EXISTS check_ins (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id     INTEGER NOT NULL,
  checkin_date TEXT NOT NULL DEFAULT (date('now')),
  created_at  TEXT DEFAULT (datetime('now')),
  FOREIGN KEY (user_id) REFERENCES users(id),
  UNIQUE(user_id, checkin_date)
);

CREATE INDEX IF NOT EXISTS idx_check_ins_user ON check_ins(user_id);
CREATE INDEX IF NOT EXISTS idx_check_ins_date ON check_ins(checkin_date);

-- 邀请记录表
CREATE TABLE IF NOT EXISTS invitations (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  inviter_id      INTEGER NOT NULL,
  invitee_id      INTEGER NOT NULL,
  invite_code     TEXT NOT NULL,
  points_reward   INTEGER DEFAULT 100,
  created_at      TEXT DEFAULT (datetime('now')),
  FOREIGN KEY (inviter_id) REFERENCES users(id),
  FOREIGN KEY (invitee_id) REFERENCES users(id),
  UNIQUE(invitee_id)
);
CREATE INDEX IF NOT EXISTS idx_invitations_inviter ON invitations(inviter_id);
CREATE INDEX IF NOT EXISTS idx_invitations_invitee ON invitations(invitee_id);

-- 访客记录表
CREATE TABLE IF NOT EXISTS visitors (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  ip          TEXT DEFAULT '',
  user_agent  TEXT DEFAULT '',
  url         TEXT DEFAULT '',
  user_id     INTEGER,
  created_at  TEXT DEFAULT (datetime('now')),
  FOREIGN KEY (user_id) REFERENCES users(id)
);
CREATE INDEX IF NOT EXISTS idx_visitors_ip ON visitors(ip);
CREATE INDEX IF NOT EXISTS idx_visitors_created ON visitors(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_visitors_user ON visitors(user_id);

-- 上传日志表（用于频率限制）
CREATE TABLE IF NOT EXISTS upload_logs (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id     INTEGER NOT NULL,
  created_at  TEXT DEFAULT (datetime('now')),
  FOREIGN KEY (user_id) REFERENCES users(id)
);
CREATE INDEX IF NOT EXISTS idx_upload_logs_user ON upload_logs(user_id);
CREATE INDEX IF NOT EXISTS idx_upload_logs_created ON upload_logs(created_at);

-- 软件版本表
CREATE TABLE IF NOT EXISTS app_versions (
  id           INTEGER PRIMARY KEY AUTOINCREMENT,
  version_name TEXT NOT NULL,
  version_code INTEGER NOT NULL,
  apk_url      TEXT NOT NULL,
  apk_key      TEXT NOT NULL,
  apk_size     INTEGER DEFAULT 0,
  changelog    TEXT DEFAULT '',
  force_update INTEGER DEFAULT 0,
  downloads    INTEGER DEFAULT 0,
  status       INTEGER DEFAULT 1,
  created_at   TEXT DEFAULT (datetime('now')),
  updated_at   TEXT DEFAULT (datetime('now'))
);
CREATE INDEX IF NOT EXISTS idx_app_versions_code ON app_versions(version_code DESC);

-- 登录尝试记录表（用于登录频率限制）
CREATE TABLE IF NOT EXISTS login_attempts (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  ip          TEXT NOT NULL,
  success     INTEGER DEFAULT 0,
  created_at  TEXT DEFAULT (datetime('now'))
);
CREATE INDEX IF NOT EXISTS idx_login_attempts_ip ON login_attempts(ip);
CREATE INDEX IF NOT EXISTS idx_login_attempts_created ON login_attempts(created_at);
