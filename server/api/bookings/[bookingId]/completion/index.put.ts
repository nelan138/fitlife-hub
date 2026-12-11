import sql from 'mssql'

export default defineClubRoute(['trainer'], async (event, actor): Promise<void> => {
  const bookingId = routeId(event, 'bookingId')

  const pool = await getDatabase()
  const result = await pool.request()
    .input('MaLH', sql.Int, bookingId)
    .input('MaNV', sql.Int, actor.profileId)
    .execute('dbo.sp_XacNhanHoanThanhPT')

  requireAffectedRow(result)
  setResponseStatus(event, 204)
})
