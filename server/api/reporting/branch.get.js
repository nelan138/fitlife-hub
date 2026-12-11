import { runClubProcedure } from '../../utils/club.js'
import { bindReportingPeriod } from '../../utils/reporting.js'

export default defineEventHandler(async (event) => {
  const { recordsets } = await runClubProcedure(event, ['manager'], 'dbo.GetBranchReport',
    request => bindReportingPeriod(request, getQuery(event)))
  const [branches, totals, attendance, plans, products] = recordsets
  /** @type {import('../../../shared/types/reporting').BranchReport} */
  const report = { branch: branches[0], totals: totals[0], attendance, plans, products }
  return report
})
