import sql from 'mssql'

export default defineClubRoute(['member', 'reception'], async function (event, actor) {
  const memberId = routeId(event, 'memberId')
  requireOwnProfile(actor, memberId)
  const pool = await getDatabase()
  const result = await pool.request().input('MaNguoiDung', sql.Int, actor.profileId).input('VaiTro', sql.VarChar(20), actor.role).input('MaHV', sql.Int, memberId)
    .execute('dbo.sp_XemLichHenSapToi')
  return result.recordset
})
