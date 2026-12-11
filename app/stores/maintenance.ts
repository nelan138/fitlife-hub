import type { MaintenanceResult } from '#shared/types/club'

export const useMaintenanceStore = defineStore('maintenance', function () {
  const request = useRequestFetch()

  function closeOverdueVisits(branchId: number) {
    return request<MaintenanceResult>('/api/branches/' + branchId + '/overdue-visit-closures', { method: 'POST' })
  }

  function refreshSpending() {
    return request<MaintenanceResult>('/api/membership-spending-refreshes', { method: 'POST' })
  }

  return { closeOverdueVisits, refreshSpending }
})
