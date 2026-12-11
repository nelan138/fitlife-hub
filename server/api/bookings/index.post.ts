import sql from 'mssql'
import { bookingRequest } from '#shared/club-input'
import type { MemberVisit, TrainerSlot, TrainingBooking } from '#shared/types/club'

export default defineClubRoute(['member', 'reception'], async (event, actor): Promise<void> => {
  const input = bookingRequest.parse(await readBody(event))
  requireOwnProfile(actor, input.memberId)

  const startsAt = new Date(input.startsAt + 'Z')

  await inClubTransaction(async (transaction) => {
    if (actor.role === 'reception') await requireStaffBranch(actor, input.branchId, transaction)

    async function memberBookings() {
      const history = await transaction.request()
        .input('MaHV', sql.Int, input.memberId)
        .execute<[MemberVisit, TrainingBooking]>('dbo.sp_XemLichSuHoiVien')

      return history.recordsets[1]
    }

    const existing = await memberBookings()
    if (existing.some(booking => booking.TrangThai !== 'Hủy' && new Date(booking.NgayGioTap).getTime() === startsAt.getTime()))
      throw createError({ statusCode: 409, statusMessage: 'Member already has a booking at this time' })

    const availability = await transaction.request()
      .input('MaNV', sql.Int, input.trainerId)
      .input('Ngay', sql.Date, input.startsAt.slice(0, 10))
      .execute<TrainerSlot>('dbo.sp_XemLichTrongHLV')

    if (!availability.recordset.some(slot => slot.GioTrong === startsAt.getUTCHours()))
      throw createError({ statusCode: 409, statusMessage: 'Trainer is unavailable' })

    await transaction.request()
      .input('MaHD', sql.Int, input.invoiceId)
      .input('MaGoi', sql.Int, input.planId)
      .input('MaNV', sql.Int, input.trainerId)
      .input('MaCN', sql.Int, input.branchId)
      .input('NgayGioTap', sql.DateTime2(0), startsAt)
      .execute('dbo.sp_DatLichPT')

    const updated = await memberBookings()
    const belongsToMember = updated.some(booking =>
      booking.TrangThai === 'Đã đặt' && booking.MaNV === input.trainerId
      && booking.MaCN === input.branchId && new Date(booking.NgayGioTap).getTime() === startsAt.getTime()
    )
    if (!belongsToMember) throw createError({ statusCode: 409, statusMessage: 'Plan is unavailable for this member' })
  })

  setResponseStatus(event, 204)
})
