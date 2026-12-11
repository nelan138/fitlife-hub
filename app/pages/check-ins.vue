<template>
  <StaffPortal title="Branch check-ins">
    <form
      class="club-form"
      @submit.prevent="load"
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
    <section v-if="user?.role === 'manager'" class="club-panel">
      <h2 class="text-xl font-semibold">Branch maintenance</h2>

      <p class="text-sm text-muted">Close open visits at the selected branch once its closing time has passed.</p>

      <UButton label="Close overdue visits" color="neutral" variant="outline" :loading="updating"  :disabled="!branchId" @click="maintain" />
    </section>
  </StaffPortal>
</template>

<script setup lang="ts">
definePageMeta({
  middleware: 'authorization',
  roles: ['reception', 'manager'],
  staffLink: { label: 'Check-ins', icon: 'i-lucide-scan-line' }
})

const store = useReportStore()
const branchId = ref<number>()
const date = ref(reportingToday())
const hour = ref('All hours')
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
</script>
