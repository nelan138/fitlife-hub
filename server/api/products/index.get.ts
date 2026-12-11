import type { CommerceItem } from '#shared/types/commerce'

export default defineClubRoute(['manager', 'executive'], async function () {
  const pool = await getDatabase()
  return (await pool.request().execute<CommerceItem>('dbo.sp_ProductDirectory')).recordset
})
