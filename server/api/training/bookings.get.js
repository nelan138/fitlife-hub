import sql from 'mssql'
import { runClubProcedure } from '../../utils/club.js'
import { selectedMemberId } from '../../utils/training.js'

export default defineEventHandler(async (event) => {
  const { memberId } = getQuery(event)
  const { recordset } = await runClubProcedure(event, ['member', 'reception'], 'dbo.GetTrainingBookings', request => request
    .input('MemberId', sql.Int, selectedMemberId(memberId)))
  return /** @type {import('../../../shared/types/training').TrainingBooking[]} */ (recordset)
})
