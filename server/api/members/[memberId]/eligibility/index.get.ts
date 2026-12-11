import sql from 'mssql'
import type { MemberEligibility } from '#shared/types/club'

export default defineClubRoute(['member', 'reception', 'manager'], async (event, actor): Promise<MemberEligibility> => {
  const memberId = routeId(event, 'memberId')

  requireOwnProfile(actor, memberId)

  const pool = await getDatabase()
  const result = await pool.request()
    .input('MaHV', sql.Int, memberId)
    .output('CoQuyen', sql.Bit)
    .execute('dbo.sp_KiemTraQuyenHoiVien')

  return { CoQuyen: result.output.CoQuyen === true }
})
