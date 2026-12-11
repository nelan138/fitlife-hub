import sql from 'mssql'
import { runClubProcedure } from '../../utils/club.js'
import { commerceCatalogResult } from '../../utils/commerce.js'

export default defineEventHandler(async (event) => {
  const includeUnstocked = getQuery(event).includeUnstocked === 'true'
  const result = await runClubProcedure(event, ['sales', 'manager'], 'dbo.CommerceCatalog', (request) => {
    request.input('Kind', sql.VarChar(10), 'retail').input('IncludeUnstocked', sql.Bit, includeUnstocked)
  })
  return commerceCatalogResult(result)
})
