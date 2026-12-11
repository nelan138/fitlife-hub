export interface TrainingBranch {
  id: number
  name: string
  opens: string
  closes: string
}

export interface TrainingPlan {
  invoiceId: number
  planId: number
  name: string
  expires: string
  remaining: number
}

interface TrainingSlot {
  trainerId: number
  trainer: string
  slotHour: number
}

export interface TrainingAvailability {
  plans: TrainingPlan[]
  slots: TrainingSlot[]
}

export interface TrainingBooking {
  id: number
  starts: string
  trainer: string
  branch: string
}

export interface TeachingSession {
  id: number
  starts: string
  member: string
  branch: string
  status: string
  canComplete: boolean
}

export interface BranchVisit {
  memberId: number
  member: string
  entered: string
  exited: string | null
  gate: string
}

export const sessionStatus: Record<string, string> = {
  'Đã đặt': 'Booked',
  'Đã hoàn thành': 'Completed',
  'Hủy': 'Cancelled'
}
