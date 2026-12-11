import sql from 'mssql'
import { z } from 'zod'
import type { StaffProfile } from '#shared/types/reporting'

export default defineClubRoute(['executive', 'manager', 'trainer', 'sales', 'reception'], async function (event, actor) {
  const id = routeId(event, 'staffId')
  if (!['manager', 'executive'].includes(actor.role) && id !== actor.profileId)
    throw createError({ statusCode: 403, statusMessage: 'Access denied' })
  const { month } = z.strictObject({ month: z.string().regex(/^(?!0000)\d{4}-(0[1-9]|1[0-2])$/) }).parse(getQuery(event))
  const pool = await getDatabase()
  const result = await pool.request().input('MaNguoiDung', sql.Int, actor.profileId).input('VaiTro', sql.VarChar(20), actor.role)
    .input('MaNV', sql.Int, id).input('Thang', sql.Date, month + '-01')
    .execute<[StaffProfile['employee'], StaffProfile['assignments'][number], NonNullable<StaffProfile['overall']>, Omit<StaffProfile['earnings'][number], 'commission'>]>('dbo.sp_TraCuuNhanVien')
  const [employees, assignments, totals, earnings] = result.recordsets
  const employee = employees[0]
  if (!employee) throw createError({ statusCode: 404, statusMessage: 'Employee not found' })
  return { employee, assignments, overall: employee.jobTitle === 'HLV' ? totals[0]! : null, earnings }
})
