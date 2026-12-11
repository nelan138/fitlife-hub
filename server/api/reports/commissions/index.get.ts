import sql from 'mssql'
import { commissionQuery } from '#shared/club-input'
import type { MonthlyCommission } from '#shared/types/club'

export default defineClubRoute(['executive'], async (event): Promise<MonthlyCommission[]> => {
  const input = commissionQuery.parse(getQuery(event))

  const pool = await getDatabase()
  const result = await pool.request()
    .input('Thang', sql.Int, input.month)
    .input('Nam', sql.Int, input.year)
    .input('TyLe', sql.Int, input.rate)
    .execute<MonthlyCommission>('dbo.sp_TinhHoaHongThang')

  return result.recordset
})
