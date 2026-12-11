import sql from 'mssql'
import { runClubProcedure } from '../../../../utils/club.js'
import { selectedMemberId, trainingInt } from '../../../../utils/training.js'

export default defineEventHandler(async (event) => {
  const body = await readBody(event)
  await runClubProcedure(event, ['member', 'reception'], 'dbo.CancelTrainingBooking', request => request
    .input('MemberId', sql.Int, selectedMemberId(body?.memberId))
    .input('BookingId', sql.Int, trainingInt(getRouterParam(event, 'id'), 'booking')))
  return { ok: true }
})
