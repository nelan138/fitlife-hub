import sql from 'mssql'
import { runClubProcedure } from '../../utils/club.js'
import { trainingInt } from '../../utils/training.js'

export default defineEventHandler(async (event) => {
  const { hour } = getQuery(event)
  const { recordsets } = await runClubProcedure(event, ['reception'], 'dbo.GetBranchVisits', request => request
    .input('Hour', sql.Int, hour == null ? null : trainingInt(hour, 'entry hour', 0, 23)))
  /** @type {{ day: string, branch: string, visits: import('../../../shared/types/training').BranchVisit[] }} */
  const result = { ...recordsets[0][0], visits: recordsets[1] }
  return result
})
