<template>
  <StaffPortal title="Branch reports">
    <ReportingPeriodPicker
      :filter="filter"
      @apply="filter = $event"
    />

    <ReportingError
      v-if="error"
      :error="error"
      @retry="refresh()"
    />

    <div
      v-else-if="data"
      class="space-y-8"
      :aria-busy="status === 'pending'"
    >
      <ReportingRevenue
        :scope="data.branch.name"
        :totals="data.totals"
        :starts="data.branch.starts"
        :ends="data.branch.ends"
      />

      <div class="grid gap-7 lg:grid-cols-2">
        <ReportingTable
          title="Best-selling plans"
          :columns="['Plan', 'Sales']"
          :empty="data.plans.length ? undefined : 'No service plans were sold in this period.'"
        >
          <tr
            v-for="plan in data.plans"
            :key="plan.id"
          >
            <td>{{ plan.name }}</td>

            <td>{{ plan.units }}</td>
          </tr>
        </ReportingTable>

        <ReportingTable
          title="Best-selling products"
          :columns="['Product', 'Units sold']"
          :empty="data.products.length ? undefined : 'No retail products were sold in this period.'"
        >
          <tr
            v-for="product in data.products"
            :key="product.id"
          >
            <td>{{ product.name }}</td>

            <td>{{ product.units }}</td>
          </tr>
        </ReportingTable>
      </div>

      <ReportingTable
        title="Occupancy by hour"
        :columns="['Time slot', 'Members present', 'Occupancy']"
        :description="reportingDateLabel(data.branch.attendanceDate) + ' · ' + data.branch.capacity + ' places. Each member counts once per slot they attended.'"
      >
        <tr
          v-for="slot in data.attendance"
          :key="slot.starts"
        >
          <td class="whitespace-nowrap tabular-nums">
            {{ slot.starts }} – {{ slot.ends }}
          </td>

          <td>{{ slot.members }}</td>

          <td>
            <div class="flex items-center gap-3">
              <span class="w-16 tabular-nums">{{ slot.occupancy }}%</span>

              <span
                aria-hidden="true"
                class="h-2 w-20 overflow-hidden rounded-full bg-elevated sm:w-36"
              >
                <span
                  class="block h-full rounded-full bg-brand-violet"
                  :style="{ width: Math.min(slot.occupancy, 100) + '%' }"
                />
              </span>
            </div>
          </td>
        </tr>
      </ReportingTable>
    </div>
  </StaffPortal>
</template>

<script setup lang="ts">
import type { BranchReport, ReportFilter } from '#shared/types/reporting'

definePageMeta({
  middleware: 'authorization',
  roles: ['manager'],
  staffLink: { label: 'Branch overview', icon: 'i-lucide-chart-column' }
})

const filter = ref<ReportFilter>({ date: reportingToday(), period: 'month' })
const { user } = useUserSession()
const { data, error, refresh, status } = await useFetch<BranchReport>('/api/reporting/branch', {
  key: 'branch-report-' + user.value?.profileId,
  query: filter
})
</script>
