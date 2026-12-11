import type { MonthlyCommission, TrainerStatement } from '#shared/types/club'
import type { StaffProfile, StaffDirectory, StaffEmployee } from '#shared/types/reporting'
import type { StaffContactInput, StaffHireInput } from '#shared/staff-input'

export const useStaffStore = defineStore('staff', function () {
  const request = useRequestFetch()
  const training = useTrainingStore()

  function period(month: string, rate: number) {
    return { month: String(Number(month.slice(5))), year: month.slice(0, 4), rate: String(rate) }
  }

  async function directory(month: string, rate: number | null): Promise<StaffDirectory> {
    const [employees, { branches }, commissions] = await Promise.all([
      request<StaffEmployee[]>('/api/staff'), training.branches(),
      rate === null ? [] : request<MonthlyCommission[]>('/api/reports/commissions', { query: period(month, rate) })
    ])
    const trainerCommissions = commissions.map(row => ({
      trainerId: row.MaNV, trainer: employees.find(e => e.id === row.MaNV)?.name ?? '#' + row.MaNV,
      branchId: row.MaCN, branch: branches.find(b => b.id === row.MaCN)?.name ?? '#' + row.MaCN,
      sessions: row.SoBuoi, commission: row.HoaHong
    }))
    const branchCommissions = branches.map((branch) => {
      const entries = commissions.filter(row => row.MaCN === branch.id)
      return { ...branch, sessions: entries.reduce((sum, row) => sum + row.SoBuoi, 0), commission: entries.reduce((sum, row) => sum + row.HoaHong, 0) }
    })
    return { employees, branches, trainerCommissions, branchCommissions }
  }

  async function profile(id: number, month: string, rate: number | null, executive: boolean): Promise<StaffProfile> {
    const data = await request<Omit<StaffProfile, 'destinations' | 'earnings'> & { earnings: Omit<StaffProfile['earnings'][number], 'commission'>[] }>('/api/staff/' + id, { query: { month } })
    const [context, statement] = await Promise.all([
      executive ? training.branches() : null,
      data.overall && rate !== null ? request<TrainerStatement>('/api/trainers/' + id + '/statement', { query: period(month, rate) }) : null
    ])
    const earnings = data.earnings.map(row => ({ ...row, commission: statement?.commission.find(c => c.MaCN === row.branchId)?.HoaHong ?? null }))
    const assignments = statement
      ? statement.assignments.map(row => ({
          branchId: row.MaCN, branch: row.TenCN, starts: row.NgayBatDau.slice(0, 10), ends: row.NgayKetThuc?.slice(0, 10) ?? null
        }))
      : data.assignments
    return { ...data, assignments, earnings, destinations: context?.branches.filter(b => b.id !== data.employee.branchId) ?? [] }
  }

  function hire(body: StaffHireInput) {
    return request<{ id: number }>('/api/staff', { method: 'POST', body })
  }

  function update(id: number, body: StaffContactInput) {
    return request('/api/staff/' + id, { method: 'PUT', body })
  }

  function salary(id: number, salary: number) {
    return request('/api/staff/' + id + '/salary', { method: 'PUT', body: { salary } })
  }

  function transfer(id: number, branchId: number, startDate: string) {
    return request('/api/staff/' + id + '/transfers', { method: 'POST', body: { branchId, startDate } })
  }

  function end(id: number) {
    return request('/api/staff/' + id, { method: 'DELETE' })
  }

  return { directory, profile, hire, update, salary, transfer, end }
})
