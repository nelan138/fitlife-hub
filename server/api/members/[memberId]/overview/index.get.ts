import sql from 'mssql'

export default defineClubRoute(['member'], async function (event, actor) {
  requireOwnProfile(actor, routeId(event, 'memberId'))
  const pool = await getDatabase()
  const result = await pool.request().input('MaNguoiDung', sql.Int, actor.profileId).input('VaiTro', sql.VarChar(20), actor.role)
    .execute('dbo.sp_TongQuanHoiVien')
  const [members, plans, sessions, history, visits] = result.recordsets as sql.IRecordSet<unknown>[]
  if (!members?.[0]) throw createError({ statusCode: 404, statusMessage: 'Member not found' })
  return { member: members[0], plans, sessions, history, visits }
})
