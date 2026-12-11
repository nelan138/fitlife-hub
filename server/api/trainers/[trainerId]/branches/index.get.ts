import sql from 'mssql'
import { dateQuery } from '#shared/club-input'
import type { TrainerBranch } from '#shared/types/club'

export default defineClubRoute(['member', 'reception', 'trainer', 'executive'], async (event, actor): Promise<TrainerBranch[]> => {
  const trainerId = routeId(event, 'trainerId')
  const input = dateQuery.parse(getQuery(event))

  if (actor.role === 'trainer') requireOwnProfile(actor, trainerId)

  const pool = await getDatabase()
  const result = await pool.request()
    .input('MaNV', sql.Int, trainerId)
    .input('NgayDay', sql.Date, input.date)
    .execute<TrainerBranch>('dbo.sp_XacDinhChiNhanhHLV')

  return result.recordset
})
