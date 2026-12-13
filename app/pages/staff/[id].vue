<template>
  <NuxtLayout
    name="staff"
    title="Staff profile"
  >
    <NuxtLink
      v-if="['manager', 'executive'].includes(user?.role ?? '')"
      to="/staff"
      class="inline-flex items-center gap-2 text-sm font-semibold underline underline-offset-2"
    >
      <UIcon name="i-lucide-arrow-left" />

      Staff directory
    </NuxtLink>

    <UButton
      v-if="error"
      label="Try again"
      variant="outline"
      @click="refresh()"
    />

    <USkeleton
      v-else-if="pending && data?.employee.id !== Number(employeeId)"
      class="h-40 rounded-2xl"
    />

    <div
      v-else-if="data"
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

      <ClubSection
        v-if="data.overall"
        title="Trainer performance"
        :description="(user?.role === 'manager' ? 'At this branch' : 'Across all branches') + ' · All time'"
        class="space-y-5"
      >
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

        <ReportMonthForm
          :key="month"
          :month="month"
          label="Session month"
          action="View month"
          :loading="pending"
          @invalid="toast.add({ title: $event, color: 'error' })"
          @submit="month = $event"
        />

        <USkeleton
          v-if="pending"
          class="h-32 rounded-3xl"
        />

        <ReportingTable
          v-else
          :title="reportingMonthLabel(month)"
          :columns="earningsColumns"
          :numeric-columns="['Sessions', 'Average rating', 'Reviews', 'Commission']"
          :empty="data.earnings.length ? undefined : 'No sessions were completed this month. Try another month.'"
        >
          <tr
            v-for="earning in data.earnings"
            :key="earning.branchId"
          >
            <td>{{ earning.branch }}</td>

            <td class="numeric">
              {{ earning.sessions }}
            </td>

            <td class="numeric">
              {{ earning.rating === null ? 'No ratings' : earning.rating + ' / 5' }}
            </td>

            <td class="numeric">
              {{ earning.reviews }}
            </td>

            <td
              v-if="user?.role !== 'manager'"
              class="numeric"
            >
              {{ earning.commission === null ? '—' : reportingMoney(earning.commission) }}
            </td>
          </tr>
        </ReportingTable>

        <p
          v-if="!pending && user?.role !== 'manager'"
          class="text-sm font-semibold"
        >
          Total monthly commission at 10% · {{ reportingMoney(monthlyCommission) }}
        </p>
      </ClubSection>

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
        :key="data.employee.id + '/' + data.employee.branchId"
        :profile="data"
        :busy="busy"
        @invalid="toast.add({ title: $event, color: 'error' })"
        @salary="saveSalary"
        @transfer="transfer"
      />

      <StaffEmploymentForm
        v-if="user?.role === 'executive'"
        :key="data.employee.id + '/' + contactRevision"
        :employee="data.employee"
        :can-end="data.employee.id !== user?.profileId"
        :busy="busy"
        @invalid="toast.add({ title: $event, color: 'error' })"
        @end="endEmployment"
        @update="updateContact"
      />
    </div>
  </NuxtLayout>
</template>

<script setup lang="ts">
definePageMeta({
  middleware: 'authorization',
  roles: ['trainer', 'manager', 'executive', 'sales', 'reception'],
  ownProfileRoles: ['reception', 'sales', 'trainer'],
  validate: function (route) {
    return /^\d+$/.test(String(route.params.id)) && Number(route.params.id) >= 1 && Number(route.params.id) <= 2147483647
  }
})

const filters = usePageFilters()
const { user } = useUserSession()
const route = useRoute()
const month = filters.field('month', reportingToday().slice(0, 7), reportMonthPattern)
const store = useStaffStore()
const reports = useStaffReports()

const employeeId = computed(function () {
  return String(route.params.id)
})

const profileKey = computed(function () {
  return 'staff-profile-' + user.value?.profileId + '-' + employeeId.value
})

const { data, error, pending, refresh } = await usePageData(profileKey, function () {
  const executive = user.value?.role === 'executive'
  const includeCommission = executive || user.value?.role === 'trainer'

  return reports.profile(Number(employeeId.value), month.value, includeCommission, executive)
}, { watch: [month] })

const contact = computed(function () {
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

const earningsColumns = computed(function () {
  const columns = ['Teaching branch', 'Sessions', 'Average rating', 'Reviews']
  if (user.value?.role !== 'manager') columns.push('Commission')
  return columns
})

const monthlyCommission = computed(function () {
  return data.value?.earnings.reduce(function (sum, row) {
    return sum + (row.commission ?? 0)
  }, 0) ?? 0
})

type StaffAction = 'salary' | 'transfer' | 'update' | 'end'

const { run } = useClubAction()
const busy = ref<StaffAction | null>(null)
const toast = useToast()
const contactRevision = ref(0)

async function runAction(action: StaffAction, save: () => Promise<void>, message: string) {
  if (busy.value || user.value?.role !== 'executive') return

  busy.value = action
  try {
    await run(save, message)
  } finally {
    busy.value = null
  }
}

function saveSalary(amount: number) {
  const id = Number(employeeId.value)
  return runAction('salary', async function () {
    await store.salary(id, amount)
    await refresh()
  }, 'Salary saved.')
}

function transfer(branchId: number) {
  const id = Number(employeeId.value)
  return runAction('transfer', async function () {
    await store.transfer(id, branchId, reportingTomorrow())
    await refresh()
  }, 'Branch assignment saved. It starts tomorrow.')
}

function updateContact(input: StaffContactInput) {
  const id = Number(employeeId.value)
  return runAction('update', async function () {
    await store.update(id, input)
    await refresh()
    contactRevision.value++
  }, 'Contact details saved.')
}

function endEmployment() {
  if (user.value?.profileId === Number(employeeId.value)) return

  const id = Number(employeeId.value)
  return runAction('end', async function () {
    await store.end(id)
    await navigateTo('/staff')
  }, 'Employment ended.')
}
</script>
