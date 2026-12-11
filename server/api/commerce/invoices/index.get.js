import sql from 'mssql'
import { runClubProcedure } from '../../../utils/club.js'
import { commerceId, commerceKind, invalidCommerceInput } from '../../../utils/commerce.js'

export default defineEventHandler(async (event) => {
  const query = getQuery(event)
  const kind = commerceKind(query.kind)
  const page = commerceId(query.page ?? 1)
  const search = query.q ?? ''
  if (typeof search !== 'string' || search.length > 100) invalidCommerceInput('Search must be 100 characters or fewer.')
  const result = await runClubProcedure(event, ['manager'], 'dbo.ListCommerceInvoices', (request) => {
    request.input('Kind', sql.VarChar(10), kind).input('Query', sql.NVarChar(100), search.trim()).input('Page', sql.Int, page)
  })
  return { branch: result.recordsets[0][0].branch, items: result.recordsets[1].slice(0, 25), hasMore: result.recordsets[1].length > 25 }
})
