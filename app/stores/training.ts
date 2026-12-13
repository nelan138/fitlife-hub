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

  function bookingOptions(memberId: number, query: BookingOptionQuery, signal?: AbortSignal) {
    return request<BookingOptionResult>('/api/members/' + memberId + '/booking-options', { query, signal })
  }

  function availability(trainerId: number, query: DateQuery, signal?: AbortSignal) {
    return request<TrainerSlot[]>('/api/trainers/' + trainerId + '/availability', { query, signal })
  }

  function schedule(id: number, date?: string) {
    const query: Partial<DateQuery> = { date }

    return request<TeachingSession[]>('/api/trainers/' + id + '/sessions', { query })
  }

  async function book(body: BookingRequest) {
    await request('/api/bookings', { method: 'POST', body })
  }

  async function cancel(memberId: number, bookingId: number) {
    await request('/api/members/' + memberId + '/bookings/' + bookingId + '/cancellation', { method: 'PUT' })
  }

  async function rate(memberId: number, bookingId: number, score: number) {
    const body: BookingRating = { score }

    await request('/api/members/' + memberId + '/bookings/' + bookingId + '/rating', { method: 'PUT', body })
  }

  async function complete(id: number) {
    await request('/api/bookings/' + id + '/completion', { method: 'PUT' })
  }

  async function enter(memberId: number, branchId: number, device: string) {
    const body: GateEntry = { branchId, device }

    await request('/api/members/' + memberId + '/check-ins', { method: 'POST', body })
  }

  async function leave(memberId: number) {
    await request('/api/members/' + memberId + '/check-out', { method: 'POST' })
  }

  return { branches, overview, bookings, bookingOptions, availability, schedule, book, cancel, rate, complete, enter, leave }
})
