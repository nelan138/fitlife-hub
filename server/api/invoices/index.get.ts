import sql from 'mssql'
import type { CommerceReceipt } from '#shared/types/commerce'
import { z } from 'zod'

export default defineClubRoute(['member', 'manager', 'sales', 'reception'], async function (event, actor) {
  const { kind, q, page } = z.strictObject({
    kind: z.enum(['plan', 'retail']).optional(),
    q: z.string().max(100).default(''),
    page: z.coerce.number().int().min(1).max(2147483647).default(1)
  }).parse(getQuery(event))
  const pool = await getDatabase()
  const result = await pool.request().input('ActorId', sql.Int, actor.profileId).input('Role', sql.VarChar(20), actor.role)
    .input('Kind', sql.NVarChar(15), kind ? (kind === 'plan' ? 'Gói dịch vụ' : 'Sản phẩm') : null)
    .input('Search', sql.NVarChar(100), q).input('Page', sql.Int, page)
    .execute<Omit<CommerceReceipt, 'lines'>>('dbo.sp_ReadInvoices')
  return { items: result.recordset.slice(0, 20), hasMore: result.recordset.length > 20 }
})
