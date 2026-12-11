import sql from 'mssql'
import { periodQuery } from '#shared/club-input'
import type { BestSellerReport, PlanSales, ProductSales } from '#shared/types/club'

export default defineClubRoute(['manager'], async (event, actor): Promise<BestSellerReport> => {
  const branchId = routeId(event, 'branchId')
  const input = periodQuery.parse(getQuery(event))

  await requireStaffBranch(actor, branchId)

  const pool = await getDatabase()
  const result = await pool.request()
    .input('MaCN', sql.Int, branchId)
    .input('TuNgay', sql.Date, input.from)
    .input('DenNgay', sql.Date, input.to)
    .execute<[PlanSales, ProductSales]>('dbo.sp_BanChayChiNhanh')

  return { plans: result.recordsets[0], products: result.recordsets[1] }
})
