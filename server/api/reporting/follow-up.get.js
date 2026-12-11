import sql from 'mssql'
import { runClubProcedure } from '../../utils/club.js'
import { reportingInteger } from '../../utils/reporting.js'

export default defineEventHandler(async (event) => {
  const { expiryDays = 7, inactiveDays = 30 } = getQuery(event)
  const options = { min: 0, message: 'Enter a non-negative whole number of days.' }
  const { recordsets } = await runClubProcedure(event, ['manager'], 'dbo.GetMemberFollowUp', request => request
    .input('ExpiryDays', sql.Int, reportingInteger(expiryDays, options))
    .input('InactiveDays', sql.Int, reportingInteger(inactiveDays, options)))
  const [details, expiring, inactive] = recordsets
  /** @type {import('../../../shared/types/reporting').FollowUpReport} */
  const report = { ...details[0], expiring, inactive }
  return report
})
