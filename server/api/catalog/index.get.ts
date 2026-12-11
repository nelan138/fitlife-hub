import sql from 'mssql'
import type { ClubCatalog } from '#shared/types/catalog'

export default defineClubRoute(['member', 'executive'], async function (_event, actor) {
  const pool = await getDatabase()
  const result = await pool.request().input('Role', sql.VarChar(20), actor.role)
    .execute<[ClubCatalog['branches'][number], ClubCatalog['services'][number], ClubCatalog['plans'][number], ClubCatalog['products'][number], ClubCatalog['tiers'][number]]>('dbo.sp_ReadClubCatalog')
  const [branches, services, plans, products = [], tiers = []] = result.recordsets
  return { branches, services, plans, products, tiers }
})
