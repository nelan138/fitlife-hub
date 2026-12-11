import sql from 'mssql'
import { stockAdjustment } from '#shared/club-input'

export default defineClubRoute(['manager'], async (event, actor): Promise<void> => {
  const branchId = routeId(event, 'branchId')
  const productId = routeId(event, 'productId')
  const input = stockAdjustment.parse(await readBody(event))

  await requireStaffBranch(actor, branchId)

  const pool = await getDatabase()
  const result = await pool.request()
    .input('MaCN', sql.Int, branchId)
    .input('MaSP', sql.Int, productId)
    .input('SoLuongThem', sql.Int, input.quantity)
    .execute('dbo.sp_NhapHangDieuChinhTon')

  requireAffectedRow(result)
  setResponseStatus(event, 204)
})
