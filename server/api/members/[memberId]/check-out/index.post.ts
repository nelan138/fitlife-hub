import sql from 'mssql'
import type { MemberVisit, TrainingBooking } from '#shared/types/club'

export default defineClubRoute(['member', 'reception'], async (event, actor): Promise<void> => {
  const memberId = routeId(event, 'memberId')

  requireOwnProfile(actor, memberId)

  await inClubTransaction(async (transaction) => {
    const history = await transaction.request()
      .input('MaHV', sql.Int, memberId)
      .execute<[MemberVisit, TrainingBooking]>('dbo.sp_XemLichSuHoiVien')
    const open = history.recordsets[0].filter(visit => visit.ThoiGianRa === null)
    if (!open.length) throw createError({ statusCode: 409, statusMessage: 'No open check-in' })

    if (actor.role === 'reception') {
      for (const visit of open) await requireStaffBranch(actor, visit.MaCN, transaction)
    }

    const result = await transaction.request()
      .input('MaHV', sql.Int, memberId)
      .execute('dbo.sp_CheckOut')

    requireAffectedRow(result)
  })

  setResponseStatus(event, 204)
})
