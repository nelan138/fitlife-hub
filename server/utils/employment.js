import sql from 'mssql'
import { getDatabase } from './database.js'
import { runClubProcedure } from './club.js'

export async function activeEmployeeAccount(user) {
  const pool = await getDatabase()
  const { recordset } = await pool.request()
    .input('ActorId', sql.Int, user.profileId)
    .input('Role', sql.VarChar(20), user.role)
    .execute('dbo.GetActiveEmployeeAccount')
  return recordset[0]
}

export function employmentStaffId(event) {
  const value = getRouterParam(event, 'id')
  if (!/^\d+$/.test(value ?? '') || Number(value) < 1 || Number(value) > 2147483647) {
    throw createError({ statusCode: 400, statusMessage: 'Enter a valid employee ID.' })
  }
  return Number(value)
}

export async function getEmploymentForm(event, id) {
  const { recordsets } = await runClubProcedure(event, ['executive'], 'dbo.GetEmployment', request => request
    .input('EmployeeId', sql.Int, id))
  /** @type {import('../../shared/types/employment').EmploymentFormData} */
  const result = { employee: recordsets[0][0] ?? null, branches: recordsets[1] }
  return result
}

export async function saveEmployment(event, id) {
  const { user } = await requireUserSession(event)
  if (user.role !== 'executive') throw createError({ statusCode: 403, statusMessage: 'Executive access required.' })

  const body = await readBody(event) ?? {}
  const name = typeof body.name === 'string' ? body.name.trim() : ''
  const email = typeof body.email === 'string' ? body.email.trim().toLowerCase() : ''
  const phone = typeof body.phone === 'string' ? body.phone : ''
  if (!name || name.length > 100 || !/^\d{10}$/.test(phone)
    || (email && (email.length > 100 || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)))) {
    throw createError({ statusCode: 400, statusMessage: 'Check the name, email and 10-digit phone number.' })
  }
  if (body.password != null && (typeof body.password !== 'string' || body.password.length < 8 || body.password.length > 128)) {
    throw createError({ statusCode: 400, statusMessage: 'Use a sign-in password of 8 to 128 characters.' })
  }
  if (id == null) {
    if (!email || !body.password || !['reception', 'trainer', 'manager', 'sales'].includes(body.job)
      || !Number.isInteger(body.salary) || body.salary <= 0 || body.salary > 999999999999
      || !Number.isInteger(body.branchId) || body.branchId <= 0 || body.branchId > 2147483647
      || typeof body.requestId !== 'string' || !/^[0-9a-f]{8}-(?:[0-9a-f]{4}-){3}[0-9a-f]{12}$/i.test(body.requestId)) {
      throw createError({ statusCode: 400, statusMessage: 'Choose a staff role, branch and positive starting salary, and enter the login details.' })
    }
  } else if (body.job != null || body.salary != null || body.branchId != null) {
    throw createError({ statusCode: 400, statusMessage: 'Only contact details can be changed here.' })
  }
  const passwordHash = body.password ? await hashPassword(body.password) : null
  const { recordset } = await runClubProcedure(event, ['executive'], 'dbo.SaveEmployment', request => request
    .input('EmployeeId', sql.Int, id)
    .input('Name', sql.NVarChar(100), name)
    .input('Phone', sql.VarChar(10), phone)
    .input('Email', sql.VarChar(100), email || null)
    .input('Job', sql.VarChar(20), body.job ?? null)
    .input('Salary', sql.Decimal(12, 0), body.salary ?? null)
    .input('BranchId', sql.Int, body.branchId ?? null)
    .input('PasswordHash', sql.VarChar(512), passwordHash)
    .input('RequestId', sql.UniqueIdentifier, id == null ? body.requestId : null))
  return /** @type {{ id: number }} */ (recordset[0])
}
