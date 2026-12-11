<template>
  <NuxtLayout
    name="staff"
    title="Branch check-ins"
  >
    <form
      class="club-form"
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
        :empty="visits.length ? undefined : 'No matching records.'"
      >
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
      :disabled="!branchId"
      title="Branch maintenance"
      description="Close open visits at the selected branch once its closing time has passed."
      action="Close overdue visits"
      :busy="updating"
      @run="maintain"
    />
  </NuxtLayout>
</template>

<script setup lang="ts">
definePageMeta({
  key: route => route.path + JSON.stringify(route.query),
  middleware: 'authorization',
  roles: ['reception', 'manager'],
  staffLink: { label: 'Check-ins', icon: 'i-lucide-scan-line' }
})

const filters = usePageFilters()
const store = useReportStore()
const branch = Number(filters.read('branchId'))
const branchId = ref(Number.isInteger(branch) && branch > 0 && branch <= 2147483647 ? branch : undefined)
const date = ref(filters.read('date', reportingToday()))
const hour = filters.field('hour', 'All hours', /^(?:[0-9]|1[0-9]|2[0-3])$/)
const hours = ['All hours', ...Array.from({ length: 24 }, (_, index) => String(index))]
const { data, loading, load } = useReportRequest(() => store.visits(Number(branchId.value), date.value))
const visits = computed(() => data.value?.filter(row => hour.value === 'All hours' || row.KhungGio === Number(hour.value)) ?? [])
const { user } = useUserSession()
const maintenance = useMaintenanceStore()
const toast = useToast()
const updating = ref(false)

async function maintain() {
  if (updating.value || !branchId.value || user.value?.role !== 'manager') return
  updating.value = true
  try {
    const result = await maintenance.closeOverdueVisits(branchId.value)
    toast.add({ title: result.updated + ' visits closed', color: 'success' })
    await load()
  } catch (error) {
    toast.add({ title: reportingFailure(error), color: 'error' })
  } finally {
    updating.value = false
  }
}

async function apply() {
  const values = { branchId: branchId.value, date: date.value }
  if (Object.entries(values).every(([key, value]) => filters.read(key) === String(value))) await load()
  else await filters.update(values)
}

onMounted(() => {
  if (branchId.value) void load()
})
</script>
