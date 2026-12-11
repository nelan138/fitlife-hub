import sql from 'mssql'
import type { MemberVisit, TrainingBooking } from '#shared/types/club'

export default defineClubRoute(['member', 'reception'], async (event, actor): Promise<void> => {
  const memberId = routeId(event, 'memberId')
  const bookingId = routeId(event, 'bookingId')

  requireOwnProfile(actor, memberId)

  await inClubTransaction(async (transaction) => {
    const history = await transaction.request()
      .input('MaHV', sql.Int, memberId)
      .execute<[MemberVisit, TrainingBooking]>('dbo.sp_XemLichSuHoiVien')
    const booking = history.recordsets[1].find(row => row.MaLH === bookingId)
    if (!booking) throw createError({ statusCode: 404, statusMessage: 'Booking not found' })

    if (actor.role === 'reception') await requireStaffBranch(actor, booking.MaCN, transaction)

    const result = await transaction.request()
      .input('MaLH', sql.Int, bookingId)
      .execute('dbo.sp_HuyLichPT')

    requireAffectedRow(result)
  })

  setResponseStatus(event, 204)
})
