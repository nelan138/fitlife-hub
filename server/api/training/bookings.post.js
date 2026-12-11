import sql from 'mssql'
import { runClubProcedure } from '../../utils/club.js'
import { selectedMemberId, trainingDate, trainingInt } from '../../utils/training.js'

export default defineEventHandler(async (event) => {
  const body = await readBody(event) ?? {}
  await runClubProcedure(event, ['member', 'reception'], 'dbo.BookTrainingSession', request => request
    .input('MemberId', sql.Int, selectedMemberId(body.memberId))
    .input('BranchId', sql.Int, trainingInt(body.branchId, 'branch'))
    .input('TrainerId', sql.Int, trainingInt(body.trainerId, 'trainer'))
    .input('InvoiceId', sql.Int, trainingInt(body.invoiceId, 'invoice'))
    .input('PlanId', sql.Int, trainingInt(body.planId, 'plan'))
    .input('Day', sql.Date, trainingDate(body.day))
    .input('Hour', sql.Int, trainingInt(body.hour, 'session hour', 0, 23)))
  return { ok: true }
})
