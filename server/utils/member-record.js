import sql from 'mssql'
import { runClubProcedure } from './club.js'

export function memberRouteId(event) {
  const id = Number(getRouterParam(event, 'id'))
  if (!Number.isSafeInteger(id) || id <= 0 || id > 2147483647) throw createError({ statusCode: 400, statusMessage: 'Invalid member ID.' })
  return id
}

export async function saveMemberRecord(event, id) {
  const { user } = await requireUserSession(event)
  if (user.role !== 'reception') throw createError({ statusCode: 403, statusMessage: 'Reception access required.' })
  const body = await readBody(event)
  const name = typeof body?.name === 'string' ? body.name.trim() : ''
  const phone = String(body?.phone ?? '')
  const email = typeof body?.email === 'string' ? body.email.trim().toLowerCase() : ''
  const nationalId = String(body?.nationalId ?? '')
  const birthDate = String(body?.birthDate ?? '')
  const date = new Date(birthDate)
  const gender = body?.gender
  const password = body?.password ?? ''
  if (!name || name.length > 100 || !/^\d{10}$/.test(phone) || !/^\d{12}$/.test(nationalId)
    || !['Nam', 'Nữ', 'Khác'].includes(gender) || !/^\d{4}-\d{2}-\d{2}$/.test(birthDate)
    || Number.isNaN(date.getTime()) || date.toISOString().slice(0, 10) !== birthDate
    || email.length > 100 || (email && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email))) {
    throw createError({ statusCode: 400, statusMessage: 'Check the name, contact details, national ID and date of birth.' })
  }
  if (typeof password !== 'string' || (password && (!email || password.length < 8 || password.length > 128))) {
    throw createError({ statusCode: 400, statusMessage: 'For sign-in, enter an email and a password of 8–128 characters.' })
  }
  const hash = password ? await hashPassword(password) : null
  const { recordset } = await runClubProcedure(event, ['reception'], 'dbo.SaveMember', request => request
    .input('MemberId', sql.Int, id)
    .input('Name', sql.NVarChar(100), name)
    .input('Phone', sql.VarChar(10), phone)
    .input('Email', sql.VarChar(100), email || null)
    .input('NationalId', sql.VarChar(12), nationalId)
    .input('Gender', sql.NVarChar(5), gender)
    .input('BirthDate', sql.Date, date)
    .input('PasswordHash', sql.VarChar(512), hash))
  return recordset[0]
}
