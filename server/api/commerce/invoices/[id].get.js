import sql from 'mssql'
import { runClubProcedure } from '../../../utils/club.js'
import { commerceId, commerceReceiptResult } from '../../../utils/commerce.js'

export default defineEventHandler(async (event) => {
  const id = commerceId(getRouterParam(event, 'id'))
  const result = await runClubProcedure(event, ['manager', 'reception', 'sales', 'member'], 'dbo.GetCommerceReceipt', (request) => {
    request.input('InvoiceId', sql.Int, id)
  })
  return commerceReceiptResult(result)
})
