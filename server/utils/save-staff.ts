import sql from 'mssql'
import type { StaffContactInput, StaffHireInput } from '#shared/staff-input'

export async function saveStaff(id: number | null, input: StaffContactInput | StaffHireInput) {
  const jobs = { reception: 'Lễ tân', sales: 'Nhân viên bán hàng', manager: 'Quản lý chi nhánh', trainer: 'HLV' }
  const hash = input.password ? await hashPassword(input.password) : null
  return inClubTransaction(async function (transaction) {
    const request = transaction.request().input('StaffId', sql.Int, id).input('Name', sql.NVarChar(100), input.name)
      .input('Phone', sql.Char(10), input.phone).input('Email', sql.VarChar(100), input.email).input('Hash', sql.VarChar(255), hash)
    if ('job' in input) request.input('Job', sql.NVarChar(20), jobs[input.job]).input('BranchId', sql.Int, input.branchId).input('Salary', sql.Int, input.salary)
    const result = await request.execute<{ id: number }>('dbo.sp_SaveStaff')
    return result.recordset[0]!
  })
}
