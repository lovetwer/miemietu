import { get } from './request'

export interface UserPoints {
  points: number
}

export function getUserPoints() {
  return get<UserPoints>('/auth/me')
}