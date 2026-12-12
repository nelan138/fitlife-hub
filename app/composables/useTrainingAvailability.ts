export function useTrainingAvailability() {
  const training = useTrainingStore()

  return async function availableSessions(memberId: number, branch: TrainingBranch, date: string, signal?: AbortSignal): Promise<TrainingAvailability> {
    const { plans, trainers } = await training.bookingOptions(memberId, { branchId: branch.id, date }, signal)
    const now = new Date()
    const timeZone = 'Asia/Ho_Chi_Minh'
    const today = new Intl.DateTimeFormat('en-CA', { timeZone }).format(now)
    const localTime = new Intl.DateTimeFormat('en-GB', { timeZone, hour: '2-digit', minute: '2-digit', hourCycle: 'h23' }).format(now)

    async function trainerSlots(trainer: TrainerChoice) {
      const hours = await training.availability(trainer.id, { date }, signal)
      const uniqueHours = new Set<number>()
      const slots = []

      for (const { GioTrong: hour } of hours) {
        if (uniqueHours.has(hour)) continue
        uniqueHours.add(hour)

        const starts = String(hour).padStart(2, '0') + ':00'
        const ends = String(hour + 1).padStart(2, '0') + ':00'

        if (starts < branch.opens || ends > branch.closes) continue
        if (date < today || (date === today && starts <= localTime)) continue

        slots.push({ trainerId: trainer.id, trainer: trainer.name, slotHour: hour })
      }

      return slots
    }

    const groups = await Promise.all(trainers.map(trainerSlots))

    return { plans, slots: groups.flat() }
  }
}
