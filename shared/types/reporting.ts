type ReportPeriod = 'day' | 'month' | 'quarter' | 'year'

export interface ReportFilter {
  date: string
  period: ReportPeriod
}

interface ReportBranch {
  id: number
  name: string
}

export interface RevenueTotals {
  revenue: number
  planRevenue: number
  retailRevenue: number
  invoices: number
}

interface BestSeller {
  id: number
  name: string
  units: number | string
}

export interface BranchReport {
  branch: ReportBranch & { capacity: number, starts: string, ends: string, attendanceDate: string }
  totals: RevenueTotals
  attendance: { starts: string, ends: string, members: number, occupancy: number }[]
  plans: BestSeller[]
  products: BestSeller[]
}

export interface CompanyReport {
  totals: RevenueTotals & { starts: string, ends: string, rollingStart: string, rollingEnd: string }
  branches: (ReportBranch & RevenueTotals)[]
  rollingRevenue: number
  plans: { id: number, name: string, branch: string, revenue: number }[]
  tiers: { name: string, members: number, share: number }[]
}

interface Employee {
  id: number
  active: boolean
  name: string
  jobTitle: string
  phone: string
  branchId: number | null
  branch: string | null
}

interface SessionCounts {
  sessions: number
  reviews: number
  rating: number | null
}

export interface StaffDirectory {
  employees: Employee[]
  branches: ReportBranch[]
  branchCommissions: (ReportBranch & { sessions: number, commission: number })[]
  trainerCommissions: { trainerId: number, trainer: string, branchId: number, branch: string, sessions: number, commission: number }[]
}

export interface StaffProfile {
  employee: Employee & { email: string | null, salary: number | null }
  assignments: { branchId: number, branch: string, starts: string, ends: string | null }[]
  overall: SessionCounts | null
  earnings: (SessionCounts & { branchId: number, branch: string, commission: number | null })[]
  destinations: ReportBranch[]
}

interface Contact {
  id: number
  name: string
  phone: string
}

export interface FollowUpReport {
  branch: string
  asOf: string
  expiring: (Contact & { expires: string, daysLeft: number })[]
  inactive: (Contact & { lastVisit: string | null, daysAway: number | null })[]
}
