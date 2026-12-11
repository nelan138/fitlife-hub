import { runClubProcedure } from '../../utils/club.js'
import { bindReportingPeriod } from '../../utils/reporting.js'

export default defineEventHandler(async (event) => {
  const { recordsets } = await runClubProcedure(event, ['executive'], 'dbo.GetCompanyReport',
    request => bindReportingPeriod(request, getQuery(event)))
  const [totals, branches, rolling, plans, tiers] = recordsets
  /** @type {import('../../../shared/types/reporting').CompanyReport} */
  const report = { totals: totals[0], branches, rollingRevenue: rolling[0].revenue, plans, tiers }
  return report
})
