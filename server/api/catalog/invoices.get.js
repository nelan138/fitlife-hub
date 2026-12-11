import sql from 'mssql'
import { runClubProcedure } from '../../utils/club.js'

export default defineEventHandler(async (event) => {
  const page = Number(getQuery(event).page || 1)
  if (!Number.isSafeInteger(page) || page < 1 || page > 2147483647) throw createError({ statusCode: 400, statusMessage: 'Invalid page.' })
  const result = await runClubProcedure(event, ['member'], 'dbo.MemberInvoiceHistory', request => request.input('Page', sql.Int, page))
  return { rows: result.recordset.slice(0, 20), more: result.recordset.length > 20 }
})
