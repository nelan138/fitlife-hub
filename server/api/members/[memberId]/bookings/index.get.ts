import sql from 'mssql'

export default defineClubRoute(['member', 'reception'], async function (event, actor) {
  const memberId = routeId(event, 'memberId')
  requireOwnProfile(actor, memberId)
  const pool = await getDatabase()
  const result = await pool.request().input('ActorId', sql.Int, actor.profileId).input('Role', sql.VarChar(20), actor.role).input('MemberId', sql.Int, memberId)
    .execute('dbo.sp_UpcomingSessions')
  return result.recordset
})
