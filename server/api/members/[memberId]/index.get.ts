import sql from 'mssql'
import type { MemberProfile } from '#shared/types/member'

export default defineClubRoute(['reception'], async function (event) {
  const id = routeId(event, 'memberId')
  const database = await getDatabase()
  const result = await database.request().input('MaHV', sql.Int, id).execute<MemberProfile>('dbo.sp_HoSoHoiVien')

  const profile = result.recordset[0]
  if (!profile) throw createError({ statusCode: 404, statusMessage: 'Member not found' })
  return profile
})
