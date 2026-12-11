import sql from 'mssql'
import { runClubProcedure } from '../../utils/club.js'
import { employmentStaffId } from '../../utils/employment.js'

export default defineEventHandler(async (event) => {
  const body = await readBody(event)
  await runClubProcedure(event, ['executive'], 'dbo.EndEmployment', (request) => {
    if (body?.confirm !== true) throw createError({ statusCode: 400, statusMessage: 'Confirm that you want to end employment.' })
    request.input('EmployeeId', sql.Int, employmentStaffId(event))
  })
  return { ok: true }
})
