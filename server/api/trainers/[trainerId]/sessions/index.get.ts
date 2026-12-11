import sql from 'mssql'
import { z } from 'zod'

export default defineClubRoute(['trainer'], async function (event, actor) {
  requireOwnProfile(actor, routeId(event, 'trainerId'))
  const { date } = z.strictObject({ date: z.iso.date().optional() }).parse(getQuery(event))
  const pool = await getDatabase()
  const result = await pool.request().input('MaNguoiDung', sql.Int, actor.profileId).input('VaiTro', sql.VarChar(20), actor.role).input('Ngay', sql.Date, date ?? null)
    .execute('dbo.sp_XemLichDayHLV')
  return result.recordset
})
