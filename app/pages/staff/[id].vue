<template>
  <StaffPortal title="Staff profile">
    <NuxtLink
      v-if="['manager', 'executive'].includes(user?.role ?? '')"
      to="/staff"
      class="inline-flex items-center gap-2 text-sm font-semibold underline underline-offset-2"
    >
      <UIcon name="i-lucide-arrow-left" />

      Staff directory
    </NuxtLink>

    <ReportingError
      v-if="error"
      :error="error"
      @retry="refresh()"
    />

    <div
      v-else-if="data"
      :aria-busy="status === 'pending'"
      class="space-y-8"
    >
      <section class="space-y-5 rounded-3xl bg-blush p-5 text-ink sm:p-7">
        <div class="space-y-1">
          <p class="text-sm font-semibold text-rose-accent">
            {{ reportingJob(data.employee.jobTitle) }} · #{{ data.employee.id }}
          </p>

          <h2 class="font-headline text-2xl font-semibold sm:text-3xl">
            {{ data.employee.name }}
          </h2>
        </div>

        <dl class="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
          <div
            v-for="detail in contact"
            :key="detail.label"
          >
            <dt class="text-sm">
              {{ detail.label }}
            </dt>

            <dd class="break-words font-semibold">
              {{ detail.value }}
            </dd>
          </div>
        </dl>
      </section>

      <section
        v-if="data.overall"
        class="space-y-5"
      >
        <div class="space-y-1">
          <h2 class="text-xl font-semibold">
            Trainer performance
          </h2>

          <p class="text-sm text-muted">
            {{ user?.role === 'manager' ? 'At this branch' : 'Across all branches' }} · All time
          </p>
        </div>

        <dl class="flex flex-wrap gap-x-10 gap-y-4">
          <div>
            <dt class="text-sm text-muted">
              Completed sessions
            </dt>

            <dd class="text-2xl font-semibold">
              {{ data.overall.sessions }}
            </dd>
          </div>

          <div>
            <dt class="text-sm text-muted">
              Average member rating
            </dt>

            <dd class="text-2xl font-semibold">
              {{ data.overall.rating === null ? 'No ratings' : data.overall.rating + ' / 5' }}
            </dd>
          </div>

          <div>
            <dt class="text-sm text-muted">
              Member reviews
            </dt>

            <dd class="text-2xl font-semibold">
              {{ data.overall.reviews }}
            </dd>
          </div>
        </dl>

        <form
          class="club-form max-w-xl"
          @submit.prevent="applyPeriod"
        >
          <label class="club-field">
            <span>Session month</span>

            <input
              v-model="selectedMonth"
              type="month"
              min="0001-01"
              max="9998-12"
              required
            >
          </label>

          <label
            v-if="user?.role !== 'manager'"
            class="club-field"
          >
            <span>Commission rate (%)</span>

            <input
              v-model.number="selectedRate"
              type="number"
              min="0"
              max="100"
              step="1"
              required
            >
          </label>

          <button
            type="submit"
            class="club-button"
          >
            View month
          </button>
        </form>

        <ReportingTable
          :title="reportingMonthLabel(month)"
          :columns="earningsColumns"
          :empty="data.earnings.length ? undefined : 'No sessions were completed this month.'"
        >
          <tr
            v-for="earning in data.earnings"
            :key="earning.branchId"
          >
            <td>{{ earning.branch }}</td>

            <td>{{ earning.sessions }}</td>

            <td>{{ earning.rating === null ? 'No ratings' : earning.rating + ' / 5' }}</td>

            <td>{{ earning.reviews }}</td>

            <td v-if="rate !== null && user?.role !== 'manager'">
              {{ reportingMoney(earning.commission ?? 0) }}
            </td>
          </tr>
        </ReportingTable>

        <p
          v-if="rate !== null && user?.role !== 'manager'"
          class="text-sm font-semibold"
        >
          Total monthly commission · {{ reportingMoney(monthlyCommission) }}
        </p>
      </section>

      <ReportingTable
        title="Branch assignments"
        :columns="['Branch', 'Start date', 'End date']"
        :empty="data.assignments.length ? undefined : 'No branch assignments have been recorded.'"
      >
        <tr
          v-for="assignment in data.assignments"
          :key="assignment.branchId + '-' + assignment.starts"
        >
          <td>{{ assignment.branch }}</td>

          <td>{{ reportingDateLabel(assignment.starts) }}</td>

          <td>{{ assignment.ends ? reportingDateLabel(assignment.ends) : 'Current' }}</td>
        </tr>
      </ReportingTable>

      <ReportingStaffChanges
        v-if="user?.role === 'executive' && data.employee.active"
        :key="data.employee.id"
        :profile="data"
        @saved="refresh()"
      />

      <StaffEmploymentForm
        v-if="user?.role === 'executive'"
        :key="'employment-' + data.employee.id"
        :employee="data.employee"
        @changed="refresh()"
      />
    </div>
  </StaffPortal>
</template>

<script setup lang="ts">
definePageMeta({
  middleware: 'authorization',
  roles: ['trainer', 'manager', 'executive', 'sales', 'reception'],
  ownProfileRoles: ['reception', 'sales', 'trainer'],
  validate: route => /^\d+$/.test(String(route.params.id))
})

const { user } = useUserSession()
const route = useRoute()
const monthParam = route.query.month
const month = ref(typeof monthParam === 'string' && /^(?!0000|9999)\d{4}-(0[1-9]|1[0-2])$/.test(monthParam)
  ? monthParam
  : reportingToday().slice(0, 7))
const selectedMonth = ref(month.value)
const selectedRate = ref<number | null>(null)
const rate = ref<number | null>(null)
const store = useStaffStore()
const employeeId = computed(() => String(route.params.id))
const { data, error, refresh, status } = await useAsyncData(computed(() => 'staff-profile-' + user.value?.profileId + '-' + employeeId.value),
  () => store.profile(Number(employeeId.value), month.value, user.value?.role === 'manager' ? null : rate.value, user.value?.role === 'executive'),
  { watch: [month, rate] })
const contact = computed(() => {
  const employee = data.value?.employee
  if (!employee) return []
  const fields = [
    { label: 'Current branch', value: employee.branch ?? (employee.active ? 'Unassigned' : '—') },
    { label: 'Phone', value: employee.phone },
    { label: 'Email', value: employee.email ?? 'No account email' }
  ]
  if (!employee.active) fields.push({ label: 'Employment status', value: 'Former employee' })
  if (employee.salary !== null && employee.active) fields.push({ label: 'Base salary', value: reportingMoney(employee.salary) })
  return fields
})
const earningsColumns = computed(() => {
  const columns = ['Teaching branch', 'Sessions', 'Average rating', 'Reviews']
  if (rate.value !== null && user.value?.role !== 'manager') columns.push('Commission')
  return columns
})
const monthlyCommission = computed(() => data.value?.earnings.reduce((sum, row) => sum + (row.commission ?? 0), 0) ?? 0)
function applyPeriod() {
  month.value = selectedMonth.value
  rate.value = typeof selectedRate.value === 'number' ? selectedRate.value : null
}
</script>
