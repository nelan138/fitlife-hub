export interface MemberDashboardData {
  member: {
    id: number
    name: string
    email: string | null
    phone: string
    tier: string | null
    points: number
    joined: string
  }
  plans: { name: string, expires: string }[]
  sessions: { id: number, starts: string, trainer: string, branch: string }[]
  history: { id: number, starts: string, trainer: string, branch: string, status: string }[]
  visits: { branch: string, entered: string, exited: string | null }[]
}
