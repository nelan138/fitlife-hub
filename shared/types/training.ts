export type TrainingBranch = {
  id: number
  name: string
  opens: string
  closes: string
}

export type TrainingPlan = {
  invoiceId: number
  planId: number
  name: string
  expires: string
  remaining: number
}

type TrainingSlot = {
  trainerId: number
  trainer: string
  slotHour: number
}

export type TrainingAvailability = {
  plans: TrainingPlan[]
  slots: TrainingSlot[]
}

export type UpcomingBooking = {
  id: number
  starts: string
  trainer: string
  branch: string
}

export type TeachingSession = {
  id: number
  starts: string
  member: string
  branch: string
  status: string
  rating: number | null
  canComplete: boolean
}

export type TrainingContext = { today: string, branches: TrainingBranch[] }

export type TrainerChoice = { id: number, name: string }

export type BookingOptionQuery = { branchId: number, date: string }

export type BookingOptionResult = { plans: TrainingPlan[], trainers: TrainerChoice[] }
