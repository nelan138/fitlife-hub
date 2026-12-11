import sql from 'mssql'
import { runClubProcedure } from '../../utils/club.js'
import { trainingDate } from '../../utils/training.js'

export default defineEventHandler(async (event) => {
  const { day } = getQuery(event)
  const { recordset } = await runClubProcedure(event, ['trainer'], 'dbo.GetTeachingSchedule', request => request
    .input('Day', sql.Date, day == null ? null : trainingDate(day)))
  return /** @type {import('../../../shared/types/training').TeachingSession[]} */ (recordset)
})
