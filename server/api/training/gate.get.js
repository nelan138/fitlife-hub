import { runClubProcedure } from '../../utils/club.js'

export default defineEventHandler(async (event) => {
  const { recordset } = await runClubProcedure(event, ['member'], 'dbo.GetGateStatus')
  /** @type {{ branchId: number, branch: string, entered: string } | null} */
  const visit = recordset[0] ?? null
  return { visit }
})
