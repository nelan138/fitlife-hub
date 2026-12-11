import sql from 'mssql'
import { getDatabase } from '../../utils/database.js'

export default defineEventHandler(async (event) => {
  const { user } = await requireUserSession(event)
  const pool = await getDatabase()
  const { recordsets } = await pool.request()
    .input('MaHV', sql.Int, user.profileId)
    .execute('dbo.GetMemberDashboard')

  const [members, plans, sessions, history, visits] = recordsets
  if (!members[0]) throw createError({ statusCode: 404, statusMessage: 'Member profile unavailable' })

  setResponseHeader(event, 'Cache-Control', 'private, no-store')
  /** @type {import('../../../shared/types/member-dashboard').MemberDashboardData} */
  const dashboard = { member: members[0], plans, sessions, history, visits }
  return dashboard
})
