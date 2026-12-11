import sql from 'mssql'
import { dateQuery } from '#shared/club-input'
import type { OccupancyHour } from '#shared/types/club'

export default defineClubRoute(['manager'], async (event, actor): Promise<OccupancyHour[]> => {
  const branchId = routeId(event, 'branchId')
  const input = dateQuery.parse(getQuery(event))

  await requireStaffBranch(actor, branchId)

  const pool = await getDatabase()
  const result = await pool.request()
    .input('MaCN', sql.Int, branchId)
    .input('Ngay', sql.Date, input.date)
    .execute<OccupancyHour>('dbo.sp_TyLeLapDay')

  return result.recordset
})
