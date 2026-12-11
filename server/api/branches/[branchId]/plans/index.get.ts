import sql from 'mssql'
import { z } from 'zod'
import type { CommerceItem } from '#shared/types/commerce'

export default defineClubRoute(['reception', 'manager'], async function (event, actor) {
  const branchId = routeId(event, 'branchId')
  await requireStaffBranch(actor, branchId)
  const { memberId } = z.strictObject({ memberId: z.coerce.number().int().positive().max(2147483647).optional() }).parse(getQuery(event))
  const pool = await getDatabase()
  const result = await pool.request().input('MaCN', sql.Int, branchId).input('MaHV', sql.Int, memberId ?? null)
    .execute<CommerceItem>('dbo.sp_XemGoiDichVuChiNhanh')
  return result.recordset
})
