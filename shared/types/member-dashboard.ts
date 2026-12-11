import type { TrainingBooking } from './training'

export interface MemberDashboardData {
  member: {
    id: number
    name: string
    email: string | null
    phone: string
    nationalId: string
    gender: string
    birthDate: string
    spend: number
    tier: string | null
    points: number
    joined: string
  }
  plans: { name: string, expires: string }[]
  sessions: TrainingBooking[]
  history: (TrainingBooking & { status: string, rating: number | null })[]
  visits: { branchId: number, branch: string, entered: string, exited: string | null }[]
}
