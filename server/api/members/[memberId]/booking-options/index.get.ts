import sql from 'mssql'
import { z } from 'zod'

export default defineClubRoute(['member', 'reception'], async function (event, actor) {
  const memberId = routeId(event, 'memberId')
  requireOwnProfile(actor, memberId)
  const { date, branchId } = z.strictObject({ date: z.iso.date(), branchId: z.string().regex(/^\d+$/).transform(Number).pipe(z.int().positive().max(2147483647)) }).parse(getQuery(event))
  if (actor.role === 'reception') await requireStaffBranch(actor, branchId)
  const pool = await getDatabase()
  const result = await pool.request().input('Ngay', sql.Date, date).input('MaCN', sql.Int, branchId).input('MaHV', sql.Int, memberId)
    .execute('dbo.sp_TraCuuGoiVaHLVDatLich')
  const [plans, trainers] = result.recordsets as sql.IRecordSet<unknown>[]
  return { plans, trainers }
})
