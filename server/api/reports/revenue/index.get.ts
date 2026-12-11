import sql from 'mssql'
import { periodQuery } from '#shared/club-input'
import type { CompanyRevenue } from '#shared/types/club'

export default defineClubRoute(['executive'], async (event): Promise<CompanyRevenue[]> => {
  const input = periodQuery.parse(getQuery(event))

  const pool = await getDatabase()
  const result = await pool.request()
    .input('TuNgay', sql.Date, input.from)
    .input('DenNgay', sql.Date, input.to)
    .execute<CompanyRevenue>('dbo.sp_DoanhThuHeThong')

  return result.recordset
})
