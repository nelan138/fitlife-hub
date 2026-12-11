import sql from 'mssql'
import type { StockItem } from '#shared/types/club'

export default defineClubRoute(['manager'], async (event, actor): Promise<StockItem[]> => {
  const branchId = routeId(event, 'branchId')

  await requireStaffBranch(actor, branchId)

  const pool = await getDatabase()
  const result = await pool.request()
    .input('MaCN', sql.Int, branchId)
    .execute<StockItem>('dbo.sp_BaoCaoTonKho')

  return result.recordset
})
