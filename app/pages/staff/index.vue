<template>
  <NuxtLayout
    name="staff"
    title="Staff directory"
  >
    <UButton
      v-if="error"
      label="Try again"
      variant="outline"
      @click="refresh()"
    />

    <USkeleton
      v-else-if="pending && !data"
      class="h-40 rounded-2xl"
    />

    <div
      v-else-if="data"
      class="space-y-8"
    >
      <div class="space-y-4">
        <div class="club-form max-w-xl">
          <UFormField label="Find an employee">
            <UInput
              v-model="search"
              type="search"
              placeholder="Name, role, ID or phone"
              class="w-full"
            />
          </UFormField>

          <UFormField
            v-if="executive"
            label="Current branch"
          >
            <USelectMenu
              v-model="branchId"
              :items="branches"
              value-key="value"
              class="w-full"
            />
          </UFormField>

          <UFormField
            v-if="executive"
            label="Employment status"
          >
            <USelect
              v-model="employmentStatus"
              :items="statuses"
              class="w-full"
            />
          </UFormField>
        </div>

        <ReportingTable
          :title="executive ? 'Employees' : (data.branches[0]?.name ?? 'Branch employees')"
          :columns="directoryColumns"
          :empty="employees.length ? undefined : 'No employees match these filters.'"
        >
          <template
            v-if="search || (executive && (branchId !== 'all' || employmentStatus !== 'active'))"
            #empty-action
          >
            <UButton
              color="neutral"
              variant="outline"
              label="Clear filters"
              @click="filters.update({ q: undefined, branch: undefined, status: undefined })"
            />
          </template>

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
        :busy="busy ? 'hire' : null"
        @invalid="toast.add({ title: $event, color: 'error' })"
        @hire="hire"
      />

      <ClubSection
        v-if="executive"
        title="Trainer commissions · 10%"
        class="space-y-5 border-t border-default pt-6"
      >
        <ReportMonthForm
          :key="month"
          :month="month"
          label="Commission month"
          action="View commissions"
          :loading="pending"
          @invalid="toast.add({ title: $event, color: 'error' })"
          @submit="month = $event"
        />

        <USkeleton
          v-if="pending"
          class="h-32 rounded-3xl"
        />

        <div
          v-else
          class="grid gap-7 xl:grid-cols-2"
        >
          <ReportingTable
            title="Commission by branch"
            :description="monthLabel"
            :columns="['Branch', 'Taught sessions', 'Commission']"
            :numeric-columns="['Taught sessions', 'Commission']"
            :empty="data.branchCommissions.length ? undefined : 'No branches have been registered.'"
          >
            <tr
              v-for="branch in data.branchCommissions"
              :key="branch.id"
            >
              <td>{{ branch.name }}</td>

              <td class="numeric">
                {{ branch.sessions }}
              </td>

              <td class="numeric">
                {{ reportingMoney(branch.commission) }}
              </td>
            </tr>
          </ReportingTable>

          <ReportingTable
            title="Commission by trainer"
            :description="monthLabel"
            :columns="['Trainer', 'Teaching branches', 'Taught sessions', 'Total commission']"
            :numeric-columns="['Taught sessions', 'Total commission']"
            :empty="trainerTotals.length ? undefined : 'No trainers completed sessions this month. Try another month.'"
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

              <td class="numeric">
                {{ earning.sessions }}
              </td>

              <td class="numeric">
                {{ reportingMoney(earning.commission) }}
              </td>
            </tr>
          </ReportingTable>
        </div>
      </ClubSection>
    </div>
  </NuxtLayout>
</template>

<script setup lang="ts">
definePageMeta({
  middleware: 'authorization',
  roles: ['manager', 'executive'],
  staffLink: { label: 'Staff', icon: 'i-lucide-users-round' }
})

const filters = usePageFilters()
const { user } = useUserSession()

const executive = computed(function () {
  return user.value?.role === 'executive'
})

const month = filters.field('month', reportingToday().slice(0, 7), reportMonthPattern)
const store = useStaffStore()
const reports = useStaffReports()
const search = filters.field('q')
const branchId = filters.field('branch', 'all', /^(?:unassigned|[1-9]\d*)$/)
const statusFilter = filters.field('status', 'active', /^(active|former|all)?$/)

const employmentStatus = computed({
  get() {
    return statusFilter.value || 'all'
  },
  set(value: string) {
    statusFilter.value = value
  }
})

const statuses = [
  { value: 'active', label: 'Active staff' },
  { value: 'former', label: 'Former staff' },
  { value: 'all', label: 'All staff' }
]

const directoryColumns = computed(function () {
  return executive.value
    ? ['Employee', 'Role', 'Current branch', 'Phone', 'Status']
    : ['Employee', 'Role', 'Current branch', 'Phone']
})

const { data, error, pending, refresh } = await usePageData('staff-directory-' + user.value?.profileId,
  function () {
    return reports.directory(month.value, executive.value)
  }, { watch: [month] })

const branches = computed(function () {
  const items = [{ value: 'all', label: 'All branches' }]
  for (const branch of data.value?.branches ?? []) items.push({ value: String(branch.id), label: branch.name })
  items.push({ value: 'unassigned', label: 'Unassigned' })
  return items
})

const monthLabel = computed(function () {
  return reportingMonthLabel(month.value)
})

const trainerTotals = computed(function () {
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
  return [...totals.values()].sort(function (a, b) {
    return b.commission - a.commission || a.trainer.localeCompare(b.trainer, 'vi')
  })
})

const employees = computed(function () {
  const needle = normalizeSearch(search.value.trim())
  return data.value?.employees.filter(function (employee) {
    const branch = employee.branchId === null ? 'unassigned' : String(employee.branchId)
    const statusMatch = !executive.value || employmentStatus.value === 'all' || employmentStatus.value === (employee.active ? 'active' : 'former')
    const record = [employee.id, employee.name, employee.phone, reportingJob(employee.jobTitle), employee.jobTitle].join(' ')
    return statusMatch && (!executive.value || branchId.value === 'all' || branchId.value === branch) && normalizeSearch(record).includes(needle)
  }) ?? []
})

const { busy, run } = useClubAction()
const toast = useToast()

function hire(input: StaffHireInput) {
  if (!executive.value) return
  return run(async function () {
    const employee = await store.hire(input)
    await navigateTo('/staff/' + employee.id)
  }, 'Employee hired.')
}
</script>
