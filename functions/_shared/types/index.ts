export interface Env {
  DB: D1Database
  BUCKET: R2Bucket
  JWT_SECRET: string
  IMAGE_DOMAIN: string
  R2_ACCOUNT_ID: string
  R2_ACCESS_KEY_ID: string
  R2_SECRET_ACCESS_KEY: string
}

export interface User {
  id: number
  username: string
  email: string
  password: string
  avatar: string
  role: 'user' | 'admin'
  status: number
  created_at: string
  updated_at: string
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
  approved_by: number | null
  created_at: string
  updated_at: string
  expired_at: string | null
}

export interface Feedback {
  id: number
  yangmao_id: number
  user_id: number
  content: string
  rating: number
  status: number
  created_at: string
}

export interface Category {
  id: number
  name: string
  sort_order: number
  icon: string
}

export interface JwtPayload {
  sub: number
  username: string
  role: string
  exp: number
}

export interface MutualHelp {
  id: number
  user_id: number
  platform: string
  title: string
  link_url: string
  description: string
  reward_points: number
  max_proofs: number
  status: 'open' | 'completed' | 'cancelled'
  views: number
  created_at: string
  updated_at: string
}

export interface MutualHelpProof {
  id: number
  help_id: number
  user_id: number
  proof_image: string
  description: string
  status: 'pending' | 'approved' | 'rejected'
  reviewed_at: string | null
  created_at: string
}

export interface ApiResponse<T = unknown> {
  code: number
  message: string
  data: T | null
}

export interface PaginatedResponse<T> {
  code: number
  message: string
  data: {
    list: T[]
    total: number
    page: number
    size: number
  }
}
