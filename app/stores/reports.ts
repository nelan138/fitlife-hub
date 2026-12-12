export const useReportStore = defineStore('reports', function () {
  const request = useRequestFetch()

  function visits(branchId: number, date: string) {
    const query: DateQuery = { date }

    return request<DailyVisit[]>('/api/branches/' + branchId + '/check-ins', { query })
  }

  function followUp(branchId: number, query: FollowUpQuery) {
    return request<FollowUpReport>('/api/branches/' + branchId + '/member-follow-ups', { query })
  }

  async function branch(branchId: number, date: string, period: PeriodQuery) {
    const base = '/api/branches/' + branchId
    const query: DateQuery = { date }

    const [revenue, sales, occupancy, trainers] = await Promise.all([
      request<BranchRevenue[]>(base + '/revenue', { query: period }),
      request<BestSellerReport>(base + '/best-sellers', { query: period }),
      request<OccupancyHour[]>(base + '/occupancy', { query }),
      request<TrainerPerformance[]>(base + '/trainer-performance', { query: period })
    ])

    return { revenue, sales, occupancy, trainers }
  }

  async function company(period: PeriodQuery) {
    const [branches, plans, tiers] = await Promise.all([
      request<CompanyRevenue[]>('/api/reports/revenue', { query: period }),
      request<TopPlan[]>('/api/reports/top-plans'),
      request<TierDistribution[]>('/api/reports/member-tiers')
    ])

    return { branches, plans, tiers }
  }

  return { visits, followUp, branch, company }
})
