import sql from 'mssql'
import type { MemberHistory, MemberVisit, TrainingBooking } from '#shared/types/club'

export default defineClubRoute(['member', 'reception', 'manager'], async (event, actor): Promise<MemberHistory> => {
  const memberId = routeId(event, 'memberId')

  requireOwnProfile(actor, memberId)

  const pool = await getDatabase()
  const result = await pool.request()
    .input('MaHV', sql.Int, memberId)
    .execute<[MemberVisit, TrainingBooking]>('dbo.sp_XemLichSuHoiVien')

  return { visits: result.recordsets[0], bookings: result.recordsets[1] }
})
