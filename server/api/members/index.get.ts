import sql from 'mssql'
import type { MemberLookupQuery, MemberLookupResult } from '#shared/types/member'

function parseLookup(query: Record<string, unknown>): MemberLookupQuery {
  if (Object.keys(query).length !== 1)
    throw createError({ statusCode: 400, statusMessage: 'Provide exactly one member lookup field' })

  const { memberId, phone, citizenId } = query

  if (typeof memberId === 'string' && /^\d+$/.test(memberId) && Number(memberId) >= 1 && Number(memberId) <= 2147483647)
    return { memberId }

  if (typeof phone === 'string' && /^\d{10}$/.test(phone)) return { phone }

  if (typeof citizenId === 'string' && /^\d{12}$/.test(citizenId)) return { citizenId }

  throw createError({ statusCode: 400, statusMessage: 'Invalid member lookup field or value' })
}

export default defineEventHandler(async (event): Promise<MemberLookupResult[]> => {
  setResponseHeader(event, 'Cache-Control', 'no-store')

  const { user } = await requireUserSession(event)
  if (!('role' in user) || (user.role !== 'reception' && user.role !== 'manager'))
    throw createError({ statusCode: 403, statusMessage: 'Member lookup requires reception or manager access' })

  const { memberId, phone, citizenId } = parseLookup(getQuery(event))
  const database = await getDatabase()
  const result = await database.request()
    .input('MaHV', sql.Int, memberId === undefined ? null : Number(memberId))
    .input('SDT', sql.Char(10), phone ?? null)
    .input('CCCD', sql.Char(12), citizenId ?? null)
    .execute<MemberLookupResult>('dbo.sp_TraCuuHoiVien')

  return result.recordset
})
