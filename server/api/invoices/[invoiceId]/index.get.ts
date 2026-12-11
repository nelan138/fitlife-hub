import sql from 'mssql'
import type { CommerceReceipt } from '#shared/types/commerce'

export default defineClubRoute(['member', 'manager', 'reception', 'sales'], async function (event, actor) {
  const pool = await getDatabase()
  const result = await pool.request().input('ActorId', sql.Int, actor.profileId).input('Role', sql.VarChar(20), actor.role)
    .input('InvoiceId', sql.Int, routeId(event, 'invoiceId'))
    .execute<[Omit<CommerceReceipt, 'lines'>, CommerceReceipt['lines'][number]]>('dbo.sp_ReadInvoices')
  const invoice = result.recordsets[0][0]
  if (!invoice) throw createError({ statusCode: 404, statusMessage: 'Invoice not found' })
  return { ...invoice, lines: result.recordsets[1] }
})
