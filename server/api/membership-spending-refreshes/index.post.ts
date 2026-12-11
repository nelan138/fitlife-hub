import type { MaintenanceResult } from '#shared/types/club'

export default defineClubRoute(['executive'], async function () {
  return inClubTransaction(async function (transaction) {
    const result = await transaction.request()
      .execute<MaintenanceResult>('dbo.sp_CapNhatChiTieuVaHang')
    return result.recordset[0]!
  })
})
