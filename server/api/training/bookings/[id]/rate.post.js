import sql from 'mssql'
import { runClubProcedure } from '../../../../utils/club.js'
import { trainingInt } from '../../../../utils/training.js'

export default defineEventHandler(async (event) => {
  const body = await readBody(event)
  await runClubProcedure(event, ['member'], 'dbo.RateTrainingSession', request => request
    .input('BookingId', sql.Int, trainingInt(getRouterParam(event, 'id'), 'booking'))
    .input('Rating', sql.Int, trainingInt(body?.rating, 'rating from 1 to 5', 1, 5)))
  return { ok: true }
})
