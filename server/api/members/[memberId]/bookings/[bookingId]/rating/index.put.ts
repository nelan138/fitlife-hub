import sql from 'mssql'
import { bookingRating } from '#shared/club-input'
import type { MemberVisit, TrainingBooking } from '#shared/types/club'

export default defineClubRoute(['member'], async (event, actor): Promise<void> => {
  const memberId = routeId(event, 'memberId')
  const bookingId = routeId(event, 'bookingId')
  const input = bookingRating.parse(await readBody(event))

  requireOwnProfile(actor, memberId)

  await inClubTransaction(async (transaction) => {
    const history = await transaction.request()
      .input('MaHV', sql.Int, memberId)
      .execute<[MemberVisit, TrainingBooking]>('dbo.sp_XemLichSuHoiVien')
    const booking = history.recordsets[1].find(row => row.MaLH === bookingId)
    if (!booking) throw createError({ statusCode: 404, statusMessage: 'Booking not found' })

    const result = await transaction.request()
      .input('MaLH', sql.Int, bookingId)
      .input('Diem', sql.TinyInt, input.score)
      .execute('dbo.sp_DanhGiaHLV')

    requireAffectedRow(result)
  })

  setResponseStatus(event, 204)
})
