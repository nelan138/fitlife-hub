import sql from 'mssql'
import { runClubProcedure } from '../../utils/club.js'
import { commerceCatalogResult, commerceId, commerceKind } from '../../utils/commerce.js'

export default defineEventHandler(async (event) => {
  const query = getQuery(event)
  const kind = commerceKind(query.kind)
  const memberId = query.memberId == null ? null : commerceId(query.memberId)
  const result = await runClubProcedure(event, kind === 'plan' ? ['reception', 'manager'] : ['sales', 'manager'], 'dbo.CommerceCatalog', (request) => {
    request.input('Kind', sql.VarChar(10), kind).input('MemberId', sql.Int, memberId)
  })
  return commerceCatalogResult(result)
})
