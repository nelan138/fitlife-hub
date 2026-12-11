import sql from 'mssql'
import { commissionQuery } from '#shared/club-input'
import type { TrainerCommission, TrainerStatement, WorkAssignment } from '#shared/types/club'

export default defineClubRoute(['executive', 'trainer'], async (event, actor): Promise<TrainerStatement> => {
  const trainerId = routeId(event, 'trainerId')
  const input = commissionQuery.parse(getQuery(event))

  requireOwnProfile(actor, trainerId)

  const pool = await getDatabase()
  const result = await pool.request()
    .input('MaNV', sql.Int, trainerId)
    .input('Thang', sql.Int, input.month)
    .input('Nam', sql.Int, input.year)
    .input('TyLe', sql.Int, input.rate)
    .execute<[TrainerCommission, WorkAssignment]>('dbo.sp_XemHoaHongVaCongTac')

  return { commission: result.recordsets[0], assignments: result.recordsets[1] }
})
