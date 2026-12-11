import sql from 'mssql'
import { dateQuery } from '#shared/club-input'
import type { DailyVisit } from '#shared/types/club'

export default defineClubRoute(['reception', 'manager'], async (event, actor): Promise<DailyVisit[]> => {
  const branchId = routeId(event, 'branchId')
  const input = dateQuery.parse(getQuery(event))

  await requireStaffBranch(actor, branchId)

  const pool = await getDatabase()
  const result = await pool.request()
    .input('MaCN', sql.Int, branchId)
    .input('Ngay', sql.Date, input.date)
    .execute<DailyVisit>('dbo.sp_CheckInTrongNgay')

  return result.recordset
})
