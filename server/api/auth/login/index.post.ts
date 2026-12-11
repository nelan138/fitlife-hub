import sql from 'mssql'
import { loginSchema, type SessionUser } from '#shared/types/auth'

export default defineEventHandler(async (event) => {
  setResponseHeader(event, 'Cache-Control', 'no-store')

  if (getHeader(event, 'content-type')?.split(';')[0]?.trim().toLowerCase() !== 'application/json')
    throw createError({ statusCode: 415, statusMessage: 'Send login credentials as JSON' })

  const { email, password } = await readValidatedBody(event, loginSchema.parse)
  const database = await getDatabase()
  const result = await database.request()
    .input('Email', sql.VarChar(100), email)
    .execute<SessionUser & { passwordHash: string }>('dbo.sp_TraCuuDangNhap')

  const account = result.recordset[0]
  if (result.recordset.length !== 1 || !account) {
    await hashPassword(password)
    throw createError({ statusCode: 401, statusMessage: 'Incorrect email or password' })
  }

  if (!await verifyPassword(account.passwordHash, password))
    throw createError({ statusCode: 401, statusMessage: 'Incorrect email or password' })

  const { profileId, name, role } = account
  await replaceUserSession(event, { user: { profileId, name, role } })
  return sendNoContent(event)
})
