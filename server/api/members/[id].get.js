import sql from 'mssql'
import { runClubProcedure } from '../../utils/club.js'
import { memberRouteId } from '../../utils/member-record.js'

export default defineEventHandler(async (event) => {
  const id = memberRouteId(event)
  const { recordsets: [members, plans] } = await runClubProcedure(event, ['reception'], 'dbo.ReceptionMember',
    request => request.input('MemberId', sql.Int, id))
  if (!members[0]) throw createError({ statusCode: 404, statusMessage: 'Member not found.' })
  return { member: members[0], plans }
})
