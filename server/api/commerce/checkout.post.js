import sql from 'mssql'
import { runClubProcedure } from '../../utils/club.js'
import { commerceAmount, commerceId, commerceKind, commerceLines, commerceReceiptResult, commerceRequestId, invalidCommerceInput } from '../../utils/commerce.js'

export default defineEventHandler(async (event) => {
  const body = await readBody(event)
  const kind = commerceKind(body?.kind)
  const memberId = commerceId(body.memberId)
  const discount = commerceAmount(body.discount)
  const methods = { cash: 'Tiền mặt', card: 'Thẻ', vnpay: 'VNPay' }
  if (!Object.hasOwn(methods, body.payment)) invalidCommerceInput('Choose cash, card or VNPay.')
  const requestId = commerceRequestId(body.requestId)
  const lines = commerceLines(body.lines, kind)
  const result = await runClubProcedure(event, kind === 'plan' ? ['reception', 'manager'] : ['sales', 'manager'], 'dbo.CheckoutCommerce', (request) => {
    request.input('Kind', sql.VarChar(10), kind)
      .input('MemberId', sql.Int, memberId)
      .input('Payment', sql.NVarChar(10), methods[body.payment])
      .input('Discount', sql.Decimal(12, 0), discount)
      .input('RequestId', sql.UniqueIdentifier, requestId)
      .input('Lines', sql.NVarChar(sql.MAX), JSON.stringify(lines))
  })
  return commerceReceiptResult(result)
})
