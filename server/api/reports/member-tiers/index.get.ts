import type { TierDistribution } from '#shared/types/club'

export default defineClubRoute(['executive'], async (): Promise<TierDistribution[]> => {
  const pool = await getDatabase()
  const result = await pool.request()
    .execute<TierDistribution>('dbo.sp_TyLePhanBoHang')

  return result.recordset
})
