import sql from 'mssql'
import { periodQuery } from '#shared/club-input'
import type { TrainerPerformance } from '#shared/types/club'

export default defineClubRoute(['manager'], async (event, actor): Promise<TrainerPerformance[]> => {
  const branchId = routeId(event, 'branchId')
  const input = periodQuery.parse(getQuery(event))

  await requireStaffBranch(actor, branchId)

  const pool = await getDatabase()
  const result = await pool.request()
    .input('MaCN', sql.Int, branchId)
    .input('TuNgay', sql.Date, input.from)
    .input('DenNgay', sql.Date, input.to)
    .execute<TrainerPerformance>('dbo.sp_HieuSuatHLV')

  return result.recordset
})
