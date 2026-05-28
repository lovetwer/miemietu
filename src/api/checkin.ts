import { get, post } from './request'

export interface CheckinStatus {
  checkedIn: boolean
  streak: number
  total: number
  points: number
}

export interface CheckinResult {
  streak: number
  checkedIn: boolean
  pointsEarned: number
  totalPoints: number
  bonus30: boolean
  bonus365: boolean
}

export interface CheckinCalendar {
  year: number
  month: number
  checkedDates: string[]
}

export function doCheckin() {
  return post<CheckinResult>('/checkin')
}

export function checkin() {
  return post<CheckinResult>('/checkin')
}

export function getCheckinStatus() {
  return get<CheckinStatus>('/checkin/status')
}

export function getCheckinCalendar(year: number, month: number) {
  return get<CheckinCalendar>(`/checkin/calendar?year=${year}&month=${month}`)
}

export interface RedeemResult {
  redeemedPoints: number
  yuan: number
  remainingPoints: number
}

export function redeemPoints(points: number) {
  return post<RedeemResult>('/points/redeem', { points })
}
