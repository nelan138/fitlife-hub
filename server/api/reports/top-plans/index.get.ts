import type { TopPlan } from '#shared/types/club'

export default defineClubRoute(['executive'], async (): Promise<TopPlan[]> => {
  const pool = await getDatabase()
  const result = await pool.request()
    .execute<TopPlan>('dbo.sp_GoiDoanhThuCaoNhat')

  return result.recordset
})
