export interface User {
  id: number
  username: string
  email: string
  avatar: string
  role: 'user' | 'admin'
  status: number
  points: number
  invite_code: string
  created_at: string
  updated_at?: string
}

export interface Invitation {
  id: number
  inviter_id: number
  invitee_id: number
  invite_code: string
  points_reward: number
  created_at: string
  inviter_name?: string
  invitee_name?: string
}

export interface Yangmao {
  id: number
  title: string
  earnings: string
  category: string
  cover_image: string
  content: string
  source_url: string
  difficulty: 'easy' | 'medium' | 'hard'
  status: 'pending' | 'approved' | 'rejected' | 'expired'
  reject_reason: string
  views: number
  author_id: number
  author_name?: string
  author_avatar?: string
  approved_by: number | null
  created_at: string
  updated_at: string
  expired_at: string | null
  feedbacks?: Feedback[]
}

export interface Feedback {
  id: number
  yangmao_id: number
  user_id: number
  content: string
  rating: number
  status: number
  created_at: string
  username?: string
  avatar?: string
}

export interface Category {
  id: number
  name: string
  sort_order: number
  icon: string
}

export interface HotActivity {
  id: number
  title: string
  description: string
  color: string
  image_url: string
  link_url: string
  sort_order: number
  is_active: number
  created_at: string
  updated_at: string
}

export interface ApiResponse<T = unknown> {
  code: number
  message: string
  data: T
}

export interface PaginatedData<T> {
  list: T[]
  total: number
  page: number
  size: number
}

export interface PaginatedResponse<T> {
  code: number
  message: string
  data: PaginatedData<T>
}

export interface LoginRequest {
  email?: string
  username?: string
  password: string
}

export interface RegisterRequest {
  username: string
  email: string
  password: string
}

export interface AuthResponse {
  token: string
  user: User
}

export interface DashboardData {
  today_yangmao: number
  pending_count: number
  total_users: number
  today_views: number
}

export interface Visitor {
  id: number
  ip: string
  user_agent: string
  url: string
  user_id: number | null
  username: string | null
  created_at: string
}

export interface VisitorStats {
  todayVisitors: number
  todayNewUsers: number
  totalVisitors: number
  topIps: Array<{ ip: string; count: number; last_visit: string }>
  hourlyStats: Array<{ hour: string; count: number }>
}

export interface AppVersion {
  id: number
  version_name: string
  version_code: number
  apk_url: string
  apk_key: string
  apk_size: number
  changelog: string
  force_update: number
  downloads: number
  status: number
  created_at: string
  updated_at: string
}
