import sql from 'mssql'
import { runClubProcedure } from '../../../../utils/club.js'
import { reportingInteger } from '../../../../utils/reporting.js'

export default defineEventHandler(async (event) => {
  const body = await readBody(event)
  await runClubProcedure(event, ['executive'], 'dbo.TransferReportingStaff', request => request
    .input('EmployeeId', sql.Int, reportingInteger(getRouterParam(event, 'id')))
    .input('NewBranch', sql.Int, reportingInteger(body?.branchId, { message: 'Choose a valid destination branch.' })))
  return { saved: true }
})
