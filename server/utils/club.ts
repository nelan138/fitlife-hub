import sql from 'mssql'
import { z } from 'zod'

type ClubEvent = Parameters<typeof getQuery>[0]
type Role = 'member' | 'reception' | 'trainer' | 'sales' | 'manager' | 'executive'
type Actor = { role: Role, profileId: number | null }

export function defineClubRoute<T>(roles: readonly Role[], handle: (event: ClubEvent, actor: Actor) => Promise<T>) {
  return defineEventHandler(async (event) => {
    setResponseHeader(event, 'Cache-Control', 'no-store')

    const { user } = await requireUserSession(event)
    const role = roles.find(role => 'role' in user && user.role === role)
    if (!role) throw createError({ statusCode: 403, statusMessage: 'Access denied' })

    const profileId = 'profileId' in user ? user.profileId : null
    const id = typeof profileId === 'number' && Number.isInteger(profileId) && profileId > 0 ? profileId : null
    if (!id && role !== 'executive') throw createError({ statusCode: 403, statusMessage: 'Missing session profile' })

    try {
      return await handle(event, { role, profileId: id })
    } catch (error) {
      if (error instanceof z.ZodError)
        throw createError({ statusCode: 400, statusMessage: 'Invalid request', data: error.issues.map(issue => ({ path: issue.path, message: issue.message })) })

      if (error instanceof sql.RequestError && error.number === 517)
        throw createError({ statusCode: 400, statusMessage: 'Date range exceeds SQL Server limits' })

      if (error instanceof sql.RequestError && error.number !== undefined && [50000, 547, 2601, 2627, 1205].includes(error.number))
        throw createError({ statusCode: 409, statusMessage: 'Operation conflicts with current data', message: error.number === 50000 ? error.message : undefined })

      throw error
    }
  })
}

export function routeId(event: ClubEvent, key: string) {
  return z.string().regex(/^\d+$/).transform(Number).pipe(z.int().min(1).max(2147483647)).parse(getRouterParam(event, key))
}

export function requireOwnProfile(actor: Actor, id: number) {
  if ((actor.role === 'member' || actor.role === 'trainer') && actor.profileId !== id)
    throw createError({ statusCode: 403, statusMessage: 'Access denied' })
}

export async function requireStaffBranch(actor: Actor, branchId: number, transaction?: sql.Transaction) {
  const today = new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Ho_Chi_Minh' }).format(new Date())
  const connection = transaction ?? await getDatabase()
  const result = await connection.request()
    .input('MaNV', sql.Int, actor.profileId)
    .input('NgayDay', sql.Date, today)
    .execute<{ MaCN: number }>('dbo.sp_XacDinhChiNhanhHLV')

  if (!result.recordset.some(row => row.MaCN === branchId))
    throw createError({ statusCode: 403, statusMessage: 'Access denied for this branch' })
}

export function requireAffectedRow(result: { rowsAffected: number[] }) {
  if (!result.rowsAffected.some(count => count > 0))
    throw createError({ statusCode: 409, statusMessage: 'No eligible record for this operation' })
}

export async function inClubTransaction<T>(work: (transaction: sql.Transaction) => Promise<T>) {
  const pool = await getDatabase()
  const transaction = pool.transaction()
  let rolledBack = false
  transaction.on('rollback', () => {
    rolledBack = true
  })
  await transaction.begin(sql.ISOLATION_LEVEL.SERIALIZABLE)

  try {
    const result = await work(transaction)
    await transaction.commit()
    return result
  } catch (error) {
    if (!rolledBack) await transaction.rollback()
    throw error
  }
}
