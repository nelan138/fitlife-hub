import sql from 'mssql'
import { runClubProcedure } from '../../../utils/club.js'
import { reportingMonth } from '../../../utils/reporting.js'

export default defineEventHandler(async (event) => {
  const { recordsets } = await runClubProcedure(event, ['manager', 'executive'], 'dbo.GetReportingStaff',
    request => request.input('Month', sql.Date, reportingMonth(getQuery(event).month)))
  const [employees, branches, branchCommissions = [], trainerCommissions = []] = recordsets
  /** @type {import('../../../../shared/types/reporting').StaffDirectory} */
  const report = { employees, branches, branchCommissions, trainerCommissions }
  return report
})
