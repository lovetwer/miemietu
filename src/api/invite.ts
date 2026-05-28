import { get, post } from './request'

export interface InviteCodeResponse {
  invite_code: string
  points: number
  total_invited: number
}

export function getInviteCode() {
  return get<InviteCodeResponse>('/invite/my-code')
}

export function getMyInvitations() {
  return get<any[]>('/invite/my-list')
}

export function useInviteCode(invite_code: string) {
  return post<{ inviter_id: number }>('/invite/use', { invite_code })
}
