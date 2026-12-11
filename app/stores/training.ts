import type { BookingRequest, TrainerSlot } from '#shared/types/club'
import type { UpcomingBooking, TrainingBranch, TrainingContext, TrainerChoice, TrainingPlan, TeachingSession } from '#shared/types/training'
import type { MemberDashboardData } from '#shared/types/member-dashboard'

export const useTrainingStore = defineStore('training', function () {
  const request = useRequestFetch()

  function branches() {
    return request<TrainingContext>('/api/branches')
  }

  function overview(id: number) {
    return request<MemberDashboardData>('/api/members/' + id + '/overview')
  }

  function bookings(id: number, signal?: AbortSignal) {
    return request<UpcomingBooking[]>('/api/members/' + id + '/bookings', { signal })
  }

  async function availability(memberId: number, branch: TrainingBranch, date: string, signal?: AbortSignal) {
    const { plans, trainers } = await request<{ plans: TrainingPlan[], trainers: TrainerChoice[] }>('/api/members/' + memberId + '/booking-options', { query: { branchId: branch.id, date }, signal })
    const now = new Date()
    const timeZone = 'Asia/Ho_Chi_Minh'
    const today = new Intl.DateTimeFormat('en-CA', { timeZone }).format(now)
    const localTime = new Intl.DateTimeFormat('en-GB', { timeZone, hour: '2-digit', minute: '2-digit', hourCycle: 'h23' }).format(now)
    const groups = await Promise.all(trainers.map(async function (trainer) {
      const hours = await request<TrainerSlot[]>('/api/trainers/' + trainer.id + '/availability', { query: { date }, signal })
      const uniqueHours = new Set(hours.map(hour => hour.GioTrong))
      return Array.from(uniqueHours)
        .filter((hour) => {
          const starts = String(hour).padStart(2, '0') + ':00'
          const ends = String(hour + 1).padStart(2, '0') + ':00'
          return starts >= branch.opens && ends <= branch.closes && (date > today || (date === today && starts > localTime))
        })
        .map(slotHour => ({ trainerId: trainer.id, trainer: trainer.name, slotHour }))
    }))
    return { plans, slots: groups.flat() }
  }

  function schedule(id: number, date?: string) {
    return request<TeachingSession[]>('/api/trainers/' + id + '/sessions', { query: { date } })
  }

  function book(body: BookingRequest) {
    return request('/api/bookings', { method: 'POST', body })
  }

  function cancel(memberId: number, bookingId: number) {
    return request('/api/members/' + memberId + '/bookings/' + bookingId + '/cancellation', { method: 'PUT' })
  }

  function rate(memberId: number, bookingId: number, score: number) {
    return request('/api/members/' + memberId + '/bookings/' + bookingId + '/rating', { method: 'PUT', body: { score } })
  }

  function complete(id: number) {
    return request('/api/bookings/' + id + '/completion', { method: 'PUT' })
  }

  function enter(memberId: number, branchId: number, device: string) {
    return request('/api/members/' + memberId + '/check-ins', { method: 'POST', body: { branchId, device } })
  }

  function leave(memberId: number) {
    return request('/api/members/' + memberId + '/check-out', { method: 'POST' })
  }

  return { branches, overview, bookings, availability, schedule, book, cancel, rate, complete, enter, leave }
})
