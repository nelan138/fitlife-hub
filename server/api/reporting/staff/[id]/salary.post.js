import sql from 'mssql'
import { runClubProcedure } from '../../../../utils/club.js'
import { reportingInteger } from '../../../../utils/reporting.js'

export default defineEventHandler(async (event) => {
  const body = await readBody(event)
  await runClubProcedure(event, ['executive'], 'dbo.SetReportingSalary', request => request
    .input('EmployeeId', sql.Int, reportingInteger(getRouterParam(event, 'id')))
    .input('Salary', sql.Decimal(12, 0), reportingInteger(body?.salary, {
      max: 999999999999, message: 'Enter a positive base salary in whole Vietnamese dong (up to 12 digits).'
    })))
  return { saved: true }
})
