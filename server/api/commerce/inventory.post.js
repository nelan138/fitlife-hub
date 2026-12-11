import sql from 'mssql'
import { runClubProcedure } from '../../utils/club.js'
import { commerceId, commerceRequestId, invalidCommerceInput } from '../../utils/commerce.js'

export default defineEventHandler(async (event) => {
  const body = await readBody(event)
  const productId = commerceId(body?.productId)
  const requestId = commerceRequestId(body.requestId)
  const { kind, delta } = body
  if (!['receive', 'adjust'].includes(kind) || !Number.isInteger(delta) || !delta || Math.abs(delta) > 2147483647 || (kind === 'receive' && delta < 1)) {
    invalidCommerceInput('Enter a stock change in whole units. Use a positive quantity for receipts.')
  }
  const result = await runClubProcedure(event, ['manager'], 'dbo.AdjustCommerceStock', (request) => {
    request.input('ProductId', sql.Int, productId).input('Kind', sql.VarChar(10), kind)
      .input('Delta', sql.Int, delta).input('RequestId', sql.UniqueIdentifier, requestId)
  })
  return result.recordset[0]
})
