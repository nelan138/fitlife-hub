import sql from 'mssql'
import { dateQuery } from '#shared/club-input'
import type { TrainerSlot } from '#shared/types/club'

export default defineClubRoute(['member', 'reception', 'trainer'], async (event, actor): Promise<TrainerSlot[]> => {
  const trainerId = routeId(event, 'trainerId')
  const input = dateQuery.parse(getQuery(event))

  if (actor.role === 'trainer') requireOwnProfile(actor, trainerId)

  const pool = await getDatabase()
  const result = await pool.request()
    .input('MaNV', sql.Int, trainerId)
    .input('Ngay', sql.Date, input.date)
    .execute<TrainerSlot>('dbo.sp_XemLichTrongHLV')

  return result.recordset
})
