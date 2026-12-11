import sql from 'mssql'
import { productQuery } from '#shared/club-input'
import type { BranchProduct } from '#shared/types/club'

export default defineClubRoute(['sales', 'manager'], async (event, actor): Promise<BranchProduct[]> => {
  const branchId = routeId(event, 'branchId')
  const input = productQuery.parse(getQuery(event))

  await requireStaffBranch(actor, branchId)

  const pool = await getDatabase()
  const result = await pool.request()
    .input('MaCN', sql.Int, branchId)
    .input('TuKhoa', sql.NVarChar(100), input.keyword)
    .execute<BranchProduct>('dbo.sp_TraCuuSanPham')

  return result.recordset
})
