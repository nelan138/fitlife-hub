import sql from 'mssql'
import type { StaffEmployee } from '#shared/types/reporting'

export default defineClubRoute(['executive', 'manager'], async function (event, actor) {
  const pool = await getDatabase()
  const result = await pool.request().input('ActorId', sql.Int, actor.profileId).input('Role', sql.VarChar(20), actor.role)
    .execute<StaffEmployee>('dbo.sp_StaffDirectory')
  return result.recordset.map(({ id, name, phone, active, branchId, branch, jobTitle }) => ({ id, name, phone, active, branchId, branch, jobTitle }))
})
