import sql from 'mssql'
import { gateEntry } from '#shared/club-input'
import type { MemberVisit, TrainingBooking } from '#shared/types/club'

export default defineClubRoute(['member', 'reception'], async (event, actor): Promise<void> => {
  const memberId = routeId(event, 'memberId')
  const input = gateEntry.parse(await readBody(event))

  requireOwnProfile(actor, memberId)

  await inClubTransaction(async (transaction) => {
    if (actor.role === 'reception') await requireStaffBranch(actor, input.branchId, transaction)

    const history = await transaction.request()
      .input('MaHV', sql.Int, memberId)
      .execute<[MemberVisit, TrainingBooking]>('dbo.sp_XemLichSuHoiVien')

    if (history.recordsets[0].some(visit => visit.ThoiGianRa === null))
      throw createError({ statusCode: 409, statusMessage: 'Member already checked in' })

    await transaction.request()
      .input('MaHV', sql.Int, memberId)
      .input('MaCN', sql.Int, input.branchId)
      .input('ThietBi', sql.VarChar(10), input.device)
      .execute('dbo.sp_CheckIn')
  })

  setResponseStatus(event, 204)
})
