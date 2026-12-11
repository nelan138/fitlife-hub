import sql from 'mssql'
import { getDatabase } from './database.js'

export async function runClubProcedure(event, allowedRoles, procedure, bind) {
  const { user } = await requireUserSession(event)
  if (!allowedRoles.includes(user.role)) {
    throw createError({ statusCode: 403, statusMessage: 'You do not have access to this action.' })
  }

  setResponseHeader(event, 'Cache-Control', 'private, no-store')
  const pool = await getDatabase()
  const request = pool.request()
    .input('ActorId', sql.Int, user.profileId)
    .input('Role', sql.VarChar(20), user.role)
  if (bind) bind(request)

  try {
    return await request.execute(procedure)
  } catch (error) {
    if (error.number >= 50000 && error.number < 60000) {
      throw createError({ statusCode: ({ 50400: 400, 50403: 403, 50404: 404 })[error.number] || 409, statusMessage: error.message })
    }
    if ([2601, 2627].includes(error.number)) {
      throw createError({ statusCode: 409, statusMessage: 'A matching record already exists. Refresh and check the details.' })
    }
    if (error.number === 1205) {
      throw createError({ statusCode: 409, statusMessage: 'Another update is in progress. Please try again.' })
    }
    throw error
  }
}
