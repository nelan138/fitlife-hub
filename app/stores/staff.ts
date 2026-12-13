export const useStaffStore = defineStore('staff', function () {
  const request = useRequestFetch()

  function employees() {
    return request<StaffEmployee[]>('/api/staff')
  }

  function commissions(query: CommissionQuery) {
    return request<MonthlyCommission[]>('/api/reports/commissions', { query })
  }

  function profile(id: number, query: StaffProfileQuery) {
    return request<StaffProfileResult>('/api/staff/' + id, { query })
  }

  function statement(id: number, query: CommissionQuery) {
    return request<TrainerStatement>('/api/trainers/' + id + '/statement', { query })
  }

  function hire(body: StaffHireInput) {
    return request<StaffSaveResult>('/api/staff', { method: 'POST', body })
  }

  function update(id: number, body: StaffContactInput) {
    return request<StaffSaveResult>('/api/staff/' + id, { method: 'PUT', body })
  }

  async function salary(id: number, salary: number) {
    const body: StaffSalaryInput = { salary }

    await request('/api/staff/' + id + '/salary', { method: 'PUT', body })
  }

  async function transfer(id: number, branchId: number, startDate: string) {
    const body: EmployeeTransfer = { branchId, startDate }

    await request('/api/staff/' + id + '/transfers', { method: 'POST', body })
  }

  async function end(id: number) {
    await request('/api/staff/' + id, { method: 'DELETE' })
  }

  return { employees, commissions, profile, statement, hire, update, salary, transfer, end }
})
