type ReportPeriod = 'day' | 'month' | 'quarter' | 'year'

export type ReportFilter = {
  date: string
  period: ReportPeriod
}

type ReportBranch = {
  id: number
  name: string
}

export type RevenueTotals = {
  revenue: number
  planRevenue: number
  retailRevenue: number
  invoices: number
}

export type StaffEmployee = {
  id: number
  active: boolean
  name: string
  jobTitle: string
  phone: string
  branchId: number | null
  branch: string | null
}

type SessionCounts = {
  sessions: number
  reviews: number
  rating: number | null
}

export type StaffDirectory = {
  employees: StaffEmployee[]
  branches: ReportBranch[]
  branchCommissions: (ReportBranch & { sessions: number, commission: number })[]
  trainerCommissions: { trainerId: number, trainer: string, branchId: number, branch: string, sessions: number, commission: number }[]
}

export type StaffProfile = {
  employee: StaffEmployee & { email: string | null, salary: number | null }
  assignments: { branchId: number, branch: string, starts: string, ends: string | null }[]
  overall: SessionCounts | null
  earnings: (SessionCounts & { branchId: number, branch: string, commission: number | null })[]
  destinations: ReportBranch[]
}
