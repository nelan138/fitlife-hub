import sql from 'mssql'
import { z } from 'zod'

export default defineClubRoute(['executive'], async function (event) {
  const id = routeId(event, 'staffId')
  const { salary } = z.strictObject({ salary: z.int().positive().max(2147483647) }).parse(await readBody(event))
  const pool = await getDatabase()
  requireAffectedRow(await pool.request().input('MaNV', sql.Int, id).input('LuongCoBan', sql.Int, salary).execute('dbo.sp_CapNhatLuongNhanVien'))
  setResponseStatus(event, 204)
})
