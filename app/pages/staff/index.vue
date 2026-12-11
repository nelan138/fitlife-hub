<template>
  <StaffPortal title="Staff directory">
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
      <div class="space-y-4">
        <div class="club-form max-w-xl">
          <label class="club-field">
            <span>Find an employee</span>

            <input
              v-model="search"
              type="search"
              placeholder="Name, role, ID or phone"
            >
          </label>

          <label
            v-if="executive"
            class="club-field"
          >
            <span>Current branch</span>

            <select v-model="branchId">
              <option value="">All branches</option>

              <option
                v-for="branch in data.branches"
                :key="branch.id"
                :value="String(branch.id)"
              >
                {{ branch.name }}
              </option>

              <option value="unassigned">Unassigned</option>
            </select>
          </label>

          <label
            v-if="executive"
            class="club-field"
          >
            <span>Employment status</span>

            <select v-model="employmentStatus">
              <option value="active">Active staff</option>

              <option value="former">Former staff</option>

              <option value="">All staff</option>
            </select>
          </label>
        </div>

        <ReportingTable
          :title="executive ? 'Employees' : (data.branches[0]?.name ?? 'Branch employees')"
          :columns="directoryColumns"
          :empty="employees.length ? undefined : 'No employees match these filters.'"
        >
          <tr
            v-for="employee in employees"
            :key="employee.id"
          >
            <td>
              <NuxtLink
                :to="'/staff/' + employee.id"
                class="font-semibold underline underline-offset-2"
              >
                {{ employee.name }}
              </NuxtLink>

              <span class="block text-xs text-muted">#{{ employee.id }}</span>
            </td>

            <td>{{ reportingJob(employee.jobTitle) }}</td>

            <td>{{ employee.branch ?? (employee.active ? 'Unassigned' : '—') }}</td>

            <td>{{ employee.phone }}</td>

            <td v-if="executive">
              {{ employee.active ? 'Active' : 'Former' }}
            </td>
          </tr>
        </ReportingTable>
      </div>

      <StaffEmploymentForm
        v-if="executive"
        :branches="data.branches"
        @changed="refresh()"
      />

      <section
        v-if="executive"
        class="space-y-5 border-t border-default pt-6"
      >
        <h2 class="font-headline text-2xl font-semibold">
          Trainer commissions
        </h2>

        <form
          class="club-form max-w-xl"
          @submit.prevent="applyPeriod"
        >
          <label class="club-field">
            <span>Commission month</span>

            <input
              v-model="selectedMonth"
              type="month"
              min="0001-01"
              max="9998-12"
              required
            >
          </label>

          <label class="club-field">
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
            View commissions
          </button>
        </form>

        <div
          v-if="rate !== null"
          class="grid gap-7 xl:grid-cols-2"
        >
          <ReportingTable
            title="Commission by branch"
            :description="monthLabel"
            :columns="['Branch', 'Taught sessions', 'Commission']"
            :empty="data.branchCommissions.length ? undefined : 'No branches have been registered.'"
          >
            <tr
              v-for="branch in data.branchCommissions"
              :key="branch.id"
            >
              <td>{{ branch.name }}</td>

              <td>{{ branch.sessions }}</td>

              <td>{{ reportingMoney(branch.commission) }}</td>
            </tr>
          </ReportingTable>

          <ReportingTable
            title="Commission by trainer"
            :description="monthLabel"
            :columns="['Trainer', 'Teaching branches', 'Taught sessions', 'Total commission']"
            :empty="trainerTotals.length ? undefined : 'No trainers completed sessions this month.'"
          >
            <tr
              v-for="earning in trainerTotals"
              :key="earning.trainerId"
            >
              <td>
                <NuxtLink
                  :to="'/staff/' + earning.trainerId + '?month=' + month"
                  class="font-semibold underline underline-offset-2"
                >
                  {{ earning.trainer }}
                </NuxtLink>
              </td>

              <td>
                <ul class="space-y-1">
                  <li
                    v-for="item in earning.branches"
                    :key="item.branchId"
                  >
                    {{ item.branch }} · {{ reportingMoney(item.commission) }}
                  </li>
                </ul>
              </td>

              <td>{{ earning.sessions }}</td>

              <td>{{ reportingMoney(earning.commission) }}</td>
            </tr>
          </ReportingTable>
        </div>
      </section>
    </div>
  </StaffPortal>
</template>

<script setup lang="ts">
import type { StaffDirectory } from '#shared/types/reporting'

definePageMeta({
  middleware: 'authorization',
  roles: ['manager', 'executive'],
  staffLink: { label: 'Staff', icon: 'i-lucide-users-round' }
})

const { user } = useUserSession()
const executive = computed(() => user.value?.role === 'executive')
const month = ref(reportingToday().slice(0, 7))
const selectedMonth = ref(month.value)
const selectedRate = ref<number | null>(null)
const rate = ref<number | null>(null)
const store = useStaffStore()
const search = ref('')
const branchId = ref('')
const employmentStatus = ref('active')
const directoryColumns = computed(() => executive.value
  ? ['Employee', 'Role', 'Current branch', 'Phone', 'Status']
  : ['Employee', 'Role', 'Current branch', 'Phone'])
const { data, error, refresh, status } = await useAsyncData('staff-directory-' + user.value?.profileId,
  () => store.directory(month.value, executive.value ? rate.value : null), { watch: [month, rate] })
const monthLabel = computed(() => reportingMonthLabel(month.value))
const trainerTotals = computed(() => {
  type Earning = StaffDirectory['trainerCommissions'][number]
  type TrainerTotal = Pick<Earning, 'trainerId' | 'trainer' | 'sessions' | 'commission'> & { branches: Earning[] }
  const totals = new Map<number, TrainerTotal>()
  for (const row of data.value?.trainerCommissions ?? []) {
    const trainer: TrainerTotal = totals.get(row.trainerId) ?? {
      trainerId: row.trainerId, trainer: row.trainer, sessions: 0, commission: 0, branches: []
    }
    trainer.sessions += row.sessions
    trainer.commission += row.commission
    trainer.branches.push(row)
    totals.set(row.trainerId, trainer)
  }
  return [...totals.values()].sort((a, b) => b.commission - a.commission || a.trainer.localeCompare(b.trainer, 'vi'))
})
const employees = computed(() => {
  const needle = fold(search.value.trim())
  return data.value?.employees.filter((employee) => {
    const branch = employee.branchId === null ? 'unassigned' : String(employee.branchId)
    const statusMatch = !employmentStatus.value || employmentStatus.value === (employee.active ? 'active' : 'former')
    const record = [employee.id, employee.name, employee.phone, reportingJob(employee.jobTitle), employee.jobTitle].join(' ')
    return statusMatch && (!branchId.value || branchId.value === branch) && fold(record).includes(needle)
  }) ?? []
})

function fold(value: string) {
  return value.toLowerCase().normalize('NFD').replace(/\p{M}/gu, '').replaceAll('đ', 'd')
}
function applyPeriod() {
  month.value = selectedMonth.value
  rate.value = typeof selectedRate.value === 'number' ? selectedRate.value : null
}
</script>
