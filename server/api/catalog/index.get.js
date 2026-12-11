import { runClubProcedure } from '../../utils/club.js'

export default defineEventHandler(async (event) => {
  const { recordsets: [branches, services, plans, products = [], prices = [], tiers = []] } = await runClubProcedure(event, ['member', 'executive'], 'dbo.ReadClubCatalog')
  return { branches, services, plans, products, prices, tiers }
})
