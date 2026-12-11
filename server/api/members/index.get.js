import sql from 'mssql'
import { runClubProcedure } from '../../utils/club.js'

export default defineEventHandler(async (event) => {
  const { q = '' } = getQuery(event)
  if (typeof q !== 'string' || q.length > 100) throw createError({ statusCode: 400, statusMessage: 'Enter a shorter search.' })
  const result = await runClubProcedure(event, ['reception', 'sales', 'manager'], 'dbo.SearchMembers',
    request => request.input('Query', sql.NVarChar(100), q.trim()))
  return result.recordset
})
