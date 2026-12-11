<template>
  <StaffPortal title="Company reports">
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
        scope="Company-wide"
        :totals="data.totals"
        :starts="data.totals.starts"
        :ends="data.totals.ends"
      />

      <ReportingTable
        title="Branch comparison"
        :columns="['Branch', 'Plan revenue', 'Retail revenue', 'Net revenue']"
        :empty="data.branches.length ? undefined : 'No branches have been registered.'"
      >
        <tr
          v-for="branch in data.branches"
          :key="branch.id"
        >
          <td>
            <span class="font-semibold">{{ branch.name }}</span>

            <span
              aria-hidden="true"
              class="mt-1 block h-1 max-w-40 overflow-hidden rounded-full bg-elevated"
            >
              <span
                class="block h-full rounded-full bg-brand-violet"
                :style="{ width: (branch.revenue / largestRevenue * 100) + '%' }"
              />
            </span>
          </td>

          <td>{{ reportingMoney(branch.planRevenue) }}</td>

          <td>{{ reportingMoney(branch.retailRevenue) }}</td>

          <td class="font-semibold">
            {{ reportingMoney(branch.revenue) }}
          </td>
        </tr>
      </ReportingTable>

      <section class="club-panel space-y-5">
        <div class="space-y-1">
          <h2 class="font-headline text-xl font-semibold">
            Last six months
          </h2>

          <p class="text-sm text-muted">
            {{ reportingRange(data.totals.rollingStart, data.totals.rollingEnd) }}
          </p>
        </div>

        <div>
          <p class="text-sm text-muted">
            Company net revenue
          </p>

          <p class="text-3xl font-semibold tracking-tight">
            {{ reportingMoney(data.rollingRevenue) }}
          </p>
        </div>

        <ReportingTable
          title="Leading service plans"
          description="Ranked by the price recorded on each sale, before invoice discounts."
          :columns="['Plan', 'Selling branch', 'Plan sales']"
          :empty="data.plans.length ? undefined : 'No service plans were sold in the last six months.'"
        >
          <tr
            v-for="plan in data.plans"
            :key="plan.id"
          >
            <td>{{ plan.name }}</td>

            <td>{{ plan.branch }}</td>

            <td>{{ reportingMoney(plan.revenue) }}</td>
          </tr>
        </ReportingTable>
      </section>

      <ReportingTable
        title="Membership tiers"
        :description="'Current distribution across all ' + memberCount + ' registered members.'"
        :columns="['Tier', 'Members', 'Share of members']"
      >
        <tr
          v-for="tier in data.tiers"
          :key="tier.name"
        >
          <td>{{ tier.name }}</td>

          <td>{{ tier.members }}</td>

          <td>{{ tier.share }}%</td>
        </tr>
      </ReportingTable>
    </div>
  </StaffPortal>
</template>

<script setup lang="ts">
import type { CompanyReport, ReportFilter } from '#shared/types/reporting'

definePageMeta({
  middleware: 'authorization',
  roles: ['executive'],
  staffLink: { label: 'Company overview', icon: 'i-lucide-chart-column' }
})

const filter = ref<ReportFilter>({ date: reportingToday(), period: 'month' })
const { user } = useUserSession()
const { data, error, refresh, status } = await useFetch<CompanyReport>('/api/reporting/company', {
  key: 'company-report-' + user.value?.profileId,
  query: filter
})
const largestRevenue = computed(() => data.value?.branches[0]?.revenue || 1)
const memberCount = computed(() => data.value?.tiers.reduce((sum, tier) => sum + tier.members, 0) ?? 0)
</script>
