import sql from 'mssql'
import { runClubProcedure } from '../../../../utils/club.js'
import { trainingInt } from '../../../../utils/training.js'

export default defineEventHandler(async (event) => {
  await runClubProcedure(event, ['trainer'], 'dbo.CompleteTrainingSession', request => request
    .input('BookingId', sql.Int, trainingInt(getRouterParam(event, 'id'), 'booking')))
  return { ok: true }
})
