import sql from 'mssql'
import { runClubProcedure } from '../../utils/club.js'
import { trainingInt } from '../../utils/training.js'

export default defineEventHandler(async (event) => {
  const body = await readBody(event) ?? {}
  const gate = typeof body.gate === 'string' ? body.gate.trim() : ''
  if (!gate || gate.length > 10 || /[^\x20-\x7E]/.test(gate) || !['entry', 'exit'].includes(body.direction)) {
    throw createError({ statusCode: 400, statusMessage: 'Enter a gate code of up to 10 characters and choose entry or exit.' })
  }
  const { recordset } = await runClubProcedure(event, ['member'], 'dbo.ScanMemberGate', request => request
    .input('CardId', sql.Int, trainingInt(body.cardId, 'member ID'))
    .input('BranchId', sql.Int, trainingInt(body.branchId, 'branch'))
    .input('Gate', sql.VarChar(10), gate)
    .input('Direction', sql.VarChar(5), body.direction))
  return /** @type {{ direction: 'entry' | 'exit', recorded: string }} */ (recordset[0])
})
