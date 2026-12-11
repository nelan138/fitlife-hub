import sql from 'mssql'
import { runClubProcedure } from '../../utils/club.js'
import { selectedMemberId, trainingDate, trainingInt } from '../../utils/training.js'

export default defineEventHandler(async (event) => {
  const query = getQuery(event)
  const { recordsets } = await runClubProcedure(event, ['member', 'reception'], 'dbo.GetTrainingAvailability', request => request
    .input('MemberId', sql.Int, selectedMemberId(query.memberId))
    .input('BranchId', sql.Int, trainingInt(query.branchId, 'branch'))
    .input('Day', sql.Date, trainingDate(query.day)))
  /** @type {import('../../../shared/types/training').TrainingAvailability} */
  const result = { plans: recordsets[0], slots: recordsets[1] }
  return result
})
