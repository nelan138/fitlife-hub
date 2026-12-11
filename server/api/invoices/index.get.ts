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
  const result = await pool.request().input('MaNguoiDung', sql.Int, actor.profileId).input('VaiTro', sql.VarChar(20), actor.role)
    .input('LoaiHD', sql.NVarChar(15), kind ? (kind === 'plan' ? 'Gói dịch vụ' : 'Sản phẩm') : null)
    .input('TuKhoa', sql.NVarChar(100), q).input('Trang', sql.Int, page)
    .execute<Omit<CommerceReceipt, 'lines'>>('dbo.sp_TraCuuHoaDon')
  return { items: result.recordset.slice(0, 20), hasMore: result.recordset.length > 20 }
})
