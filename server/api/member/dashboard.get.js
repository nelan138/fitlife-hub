import { runClubProcedure } from '../../utils/club.js'

export default defineEventHandler(async (event) => {
  const { recordsets } = await runClubProcedure(event, ['member'], 'dbo.GetMemberDashboard')

  const [members, plans, sessions, history, visits] = recordsets
  if (!members[0]) throw createError({ statusCode: 404, statusMessage: 'Member profile unavailable' })

  /** @type {import('../../../shared/types/member-dashboard').MemberDashboardData} */
  const dashboard = { member: members[0], plans, sessions, history, visits }
  return dashboard
})
