import { runClubProcedure } from '../../utils/club.js'

export default defineEventHandler(async (event) => {
  const { recordsets } = await runClubProcedure(event, ['member', 'reception'], 'dbo.GetTrainingBranches')
  /** @type {{ today: string, branches: import('../../../shared/types/training').TrainingBranch[] }} */
  const result = { today: recordsets[0][0].today, branches: recordsets[1] }
  return result
})
