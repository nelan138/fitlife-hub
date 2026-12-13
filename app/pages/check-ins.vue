<template>
  <NuxtLayout
    name="staff"
    title="Branch check-ins"
  >
    <form
      class="club-form"
      novalidate
      @submit.prevent="apply"
    >
      <BranchIdField v-model="branchId" />

      <UFormField
        label="Visit date"
        required
      >
        <UInput
          v-model="date"
          type="date"
          class="w-full"
          required
        />
      </UFormField>

      <UButton
        type="submit"
        color="neutral"
        :loading="loading"
        label="Load visits"
      />
    </form>

    <USkeleton
      v-if="loading"
      class="h-32 rounded-3xl"
    />

    <div
      v-else-if="data"
      class="space-y-7"
    >
      <UFormField label="Entry hour">
        <USelect
          v-model="hour"
          :items="hours"
        />
      </UFormField>

      <ReportingTable
        title="Visits"
        :columns="['Member', 'Entry', 'Exit']"
        :empty="visits.length ? undefined : 'No visits match these filters. Try another date or hour.'"
      >
        <template
          v-if="hour !== 'All hours'"
          #empty-action
        >
          <UButton
            color="neutral"
            variant="outline"
            label="Show all hours"
            @click="hour = 'All hours'"
          />
        </template>

        <tr
          v-for="row in visits"
          :key="row.MaHV + row.ThoiGianVao"
        >
          <td><NuxtLink :to="'/members/' + row.MaHV">{{ row.HoTen }} · #{{ row.MaHV }}</NuxtLink></td>

          <td>{{ row.ThoiGianVao.slice(11, 19) }}</td>

          <td>{{ row.ThoiGianRa?.slice(11, 19) ?? 'Checked in' }}</td>
        </tr>
      </ReportingTable>
    </div>

    <MaintenancePanel
      v-if="user?.role === 'manager'"
      :disabled="!validBranchId(branchId)"
      title="Branch maintenance"
      description="Close open visits at the selected branch once its closing time has passed."
      action="Close overdue visits"
      :busy="updating"
      @run="maintain"
    />
  </NuxtLayout>
</template>

<script setup lang="ts">
import { dateQuery } from '#shared/club-input'

definePageMeta({
  key: function (route) {
    return route.path + JSON.stringify(route.query)
  },
  middleware: 'authorization',
  roles: ['reception', 'manager'],
  staffLink: { label: 'Check-ins', icon: 'i-lucide-scan-line' }
})

const filters = usePageFilters()
const store = useReportStore()
const branch = filters.read('branchId')
const branchId = ref(/^\d+$/.test(branch) ? Number(branch) : undefined)
const date = ref(filters.read('date', reportingToday()))
const hour = filters.field('hour', 'All hours', /^(?:[0-9]|1[0-9]|2[0-3])$/)

const hours = ['All hours', ...Array.from({ length: 24 }, function (_, index) {
  return String(index)
})]

const filterError = computed(function () {
  if (!validBranchId(branchId.value)) return 'Enter a whole branch ID from 1 to 2,147,483,647.'
  if (date.value < '0001-01-01' || !dateQuery.safeParse({ date: date.value }).success) return 'Choose a valid visit date.'
  return ''
})

const { data, loading, load } = useReportRequest(function () {
  return store.visits(Number(branchId.value), date.value)
})

const visits = computed(function () {
  return data.value?.filter(function (row) {
    return hour.value === 'All hours' || row.KhungGio === Number(hour.value)
  }) ?? []
})

const { user } = useUserSession()
const maintenance = useMaintenanceStore()
const toast = useToast()
const updating = ref(false)

async function maintain() {
  if (updating.value || !validBranchId(branchId.value) || user.value?.role !== 'manager') return

  updating.value = true
  try {
    const result = await maintenance.closeOverdueVisits(branchId.value)
    toast.add({ title: result.updated + ' visits closed', color: 'success' })
    if (!filterError.value) await load()
  } catch (error) {
    toast.add({ title: reportingFailure(error), color: 'error' })
  } finally {
    updating.value = false
  }
}

async function apply() {
  if (filterError.value) return toast.add({ title: filterError.value, color: 'error' })

  const values = { branchId: branchId.value, date: date.value }
  if (filters.matches(values)) await load()
  else await filters.update(values)
}

onMounted(function () {
  if (!branch) return
  if (filterError.value) toast.add({ title: filterError.value, color: 'error' })
  else void load()
})
</script>
