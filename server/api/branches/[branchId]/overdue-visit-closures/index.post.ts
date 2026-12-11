import type { MaintenanceResult } from '#shared/types/club'
import sql from 'mssql'

export default defineClubRoute(['manager'], async function (event, actor) {
  const branchId = routeId(event, 'branchId')
  return inClubTransaction(async function (transaction) {
    await requireStaffBranch(actor, branchId, transaction)
    const result = await transaction.request().input('MaCN', sql.Int, branchId)
      .execute<MaintenanceResult>('dbo.sp_DongLuotTapQuaGio')
    return result.recordset[0]!
  })
})
