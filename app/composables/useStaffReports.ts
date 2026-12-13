export function useStaffReports() {
  const staff = useStaffStore()
  const training = useTrainingStore()

  function period(month: string): CommissionQuery {
    return { month: String(Number(month.slice(5))), year: month.slice(0, 4) }
  }

  async function directory(month: string, includeCommission: boolean): Promise<StaffDirectory> {
    const [employees, { branches }, commissions] = await Promise.all([
      staff.employees(),
      training.branches(),
      includeCommission ? staff.commissions(period(month)) : []
    ])

    const trainerCommissions = commissions.map(function (row) {
      const employee = employees.find(function (person) {
        return person.id === row.MaNV
      })
      const branch = branches.find(function (place) {
        return place.id === row.MaCN
      })

      return {
        trainerId: row.MaNV,
        trainer: employee?.name ?? '#' + row.MaNV,
        branchId: row.MaCN,
        branch: branch?.name ?? '#' + row.MaCN,
        sessions: row.SoBuoi,
        commission: row.HoaHong
      }
    })

    const branchCommissions = branches.map(function (branch) {
      let sessions = 0
      let commission = 0

      for (const row of commissions) {
        if (row.MaCN !== branch.id) continue
        sessions += row.SoBuoi
        commission += row.HoaHong
      }

      return { ...branch, sessions, commission }
    })

    return { employees, branches, trainerCommissions, branchCommissions }
  }

  async function profile(id: number, month: string, includeCommission: boolean, executive: boolean): Promise<StaffProfile> {
    const data = await staff.profile(id, { month })
    const [context, statement] = await Promise.all([
      executive ? training.branches() : null,
      data.overall && includeCommission ? staff.statement(id, period(month)) : null
    ])

    const earnings = data.earnings.map(function (row) {
      const payment = statement?.commission.find(function (entry) {
        return entry.MaCN === row.branchId
      })

      return { ...row, commission: payment?.HoaHong ?? null }
    })

    const assignments = statement?.assignments.map(function (row) {
      return {
        branchId: row.MaCN,
        branch: row.TenCN,
        starts: row.NgayBatDau.slice(0, 10),
        ends: row.NgayKetThuc?.slice(0, 10) ?? null
      }
    }) ?? data.assignments

    const destinations = context?.branches.filter(function (branch) {
      return branch.id !== data.employee.branchId
    }) ?? []

    return { ...data, assignments, earnings, destinations }
  }

  return { directory, profile }
}
