import sql from 'mssql'
import { getDatabase } from '../../utils/database.js'

export default defineEventHandler(async (event) => {
  const body = await readBody(event)
  const email = typeof body?.email === 'string' ? body.email.trim() : ''
  if (!email || email.length > 100 || typeof body.password !== 'string'
    || !body.password.length || body.password.length > 1024) {
    throw createError({ statusCode: 400, statusMessage: 'Enter your email and password' })
  }

  const pool = await getDatabase()
  const result = await pool.request().input('Email', sql.VarChar(100), email).execute('dbo.GetLoginAccount')
  const account = result.recordset[0]
  if (!account?.AccountRole || !await verifyPassword(account.PasswordHash, body.password)) {
    throw createError({ statusCode: 401, statusMessage: 'Incorrect email or password' })
  }

  await replaceUserSession(event, {
    user: { name: account.DisplayName, role: account.AccountRole, profileId: account.ProfileId }
  })
  return { ok: true }
})
