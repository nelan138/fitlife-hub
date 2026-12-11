import sql from 'mssql'

export default defineClubRoute(['member', 'reception', 'manager', 'sales', 'executive'], async function (_event, actor) {
  const pool = await getDatabase()
  const result = await pool.request().input('StaffId', sql.Int, ['member', 'executive'].includes(actor.role) ? null : actor.profileId)
    .execute('dbo.sp_PortalBranches')
  return { today: new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Ho_Chi_Minh' }).format(new Date()), branches: result.recordset }
})
