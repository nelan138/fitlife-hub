import sql from 'mssql'
import { employeeTransfer } from '#shared/club-input'

export default defineClubRoute(['executive'], async (event): Promise<void> => {
  const staffId = routeId(event, 'staffId')
  const input = employeeTransfer.parse(await readBody(event))

  const pool = await getDatabase()
  await pool.request()
    .input('MaNV', sql.Int, staffId)
    .input('MaCNMoi', sql.Int, input.branchId)
    .input('NgayChuyen', sql.Date, input.startDate)
    .execute('dbo.sp_DieuChuyenNhanVien')
  setResponseStatus(event, 204)
})
