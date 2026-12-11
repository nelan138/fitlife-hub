import sql from 'mssql'
import { followUpQuery } from '#shared/club-input'
import type { ExpiringMembership, FollowUpReport, InactiveMember } from '#shared/types/club'

export default defineClubRoute(['manager', 'reception'], async (event, actor): Promise<FollowUpReport> => {
  const branchId = routeId(event, 'branchId')
  const input = followUpQuery.parse(getQuery(event))

  await requireStaffBranch(actor, branchId)

  const pool = await getDatabase()
  const result = await pool.request()
    .input('MaCN', sql.Int, branchId)
    .input('SoNgayHetHan', sql.Int, input.expiringDays)
    .input('SoNgayVang', sql.Int, input.absentDays)
    .execute<[ExpiringMembership, InactiveMember]>('dbo.sp_HoiVienCanChamSoc')

  return { expiring: result.recordsets[0], inactive: result.recordsets[1] }
})
