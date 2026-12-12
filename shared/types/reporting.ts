import type { z } from 'zod'
import type { staffContact, staffHire } from '../staff-input'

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

export type StaffContactInput = z.input<typeof staffContact>

export type StaffHireInput = z.input<typeof staffHire>

export type StaffSalaryInput = { salary: number }

export type StaffSaveResult = { id: number }

export type StaffProfileQuery = { month: string }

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

export type StaffProfileResult = {
  employee: StaffEmployee & { email: string | null, salary: number | null }
  assignments: { branchId: number, branch: string, starts: string, ends: string | null }[]
  overall: SessionCounts | null
  earnings: (SessionCounts & { branchId: number, branch: string })[]
}

export type StaffProfile = Omit<StaffProfileResult, 'earnings'> & {
  earnings: (StaffProfileResult['earnings'][number] & { commission: number | null })[]
  destinations: ReportBranch[]
}
