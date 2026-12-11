import sql from 'mssql'
import { runClubProcedure } from '../../../../utils/club.js'
import { reportingInteger, reportingMonth } from '../../../../utils/reporting.js'

export default defineEventHandler(async (event) => {
  const { recordsets } = await runClubProcedure(event, ['manager', 'executive', 'reception', 'trainer', 'sales'],
    'dbo.GetReportingStaffProfile', request => request
      .input('EmployeeId', sql.Int, reportingInteger(getRouterParam(event, 'id')))
      .input('Month', sql.Date, reportingMonth(getQuery(event).month)))
  const [employees, assignments, performance, earnings, destinations] = recordsets
  /** @type {import('../../../../../shared/types/reporting').StaffProfile} */
  const profile = { employee: employees[0], assignments, overall: performance[0] ?? null, earnings, destinations }
  return profile
})
