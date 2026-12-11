<template>
  <StaffPortal title="Company reports">
    <form
      class="club-form"
      @submit.prevent="load"
    >
      <UFormField
        label="From"
        required
      >
        <UInput
          v-model="from"
          type="date"
          required
        />
      </UFormField>

      <UFormField
        label="Through"
        required
      >
        <UInput
          v-model="to"
          type="date"
          :min="from"
          required
        />
      </UFormField>

      <UButton
        type="submit"
        color="neutral"
        :loading="loading"
        label="View company report"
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
      <p class="text-xl font-semibold">
        Net revenue · {{ reportingMoney(total) }}
      </p>

      <ReportingTable
        title="Branch comparison"
        :columns="['Branch', 'Revenue']"
        :empty="data.branches.length ? undefined : 'No matching records.'"
      >
        <tr
          v-for="row in data.branches"
          :key="row.MaCN"
        >
          <td>{{ row.TenCN }}</td>

          <td>{{ reportingMoney(row.DoanhThu) }}</td>
        </tr>
      </ReportingTable>

      <ReportingTable
        title="Leading plans in the past six months"
        :columns="['Plan', 'Revenue']"
        :empty="data.plans.length ? undefined : 'No matching records.'"
      >
        <tr
          v-for="row in data.plans"
          :key="row.TenGoi"
        >
          <td>{{ row.TenGoi }}</td>

          <td>{{ reportingMoney(row.DoanhThu) }}</td>
        </tr>
      </ReportingTable>

      <ReportingTable
        title="Current membership tiers"
        :columns="['Tier', 'Members', 'Share']"
        :empty="data.tiers.length ? undefined : 'No matching records.'"
      >
        <tr
          v-for="row in data.tiers"
          :key="row.Hang"
        >
          <td>{{ row.Hang }}</td>

          <td>{{ row.SoHoiVien }}</td>

          <td>{{ row.TyLe }}%</td>
        </tr>
      </ReportingTable>
    </div>
    <section class="club-panel">
      <h2 class="text-xl font-semibold">Membership maintenance</h2>

      <p class="text-sm text-muted">Recalculate 12-month spending and membership tiers for all members.</p>

      <UButton label="Refresh spending and tiers" color="neutral" variant="outline" :loading="updating"  @click="maintain" />
    </section>
  </StaffPortal>
</template>

<script setup lang="ts">
definePageMeta({
  middleware: 'authorization',
  roles: ['executive'],
  staffLink: { label: 'Company overview', icon: 'i-lucide-chart-column' }
})

const store = useReportStore()
const to = ref(reportingToday())
const from = ref(to.value.slice(0, 8) + '01')
const { data, loading, load } = useReportRequest(() => store.company({ from: from.value, to: to.value }))
const total = computed(() => data.value?.branches.reduce((sum, row) => sum + row.DoanhThu, 0) ?? 0)

onMounted(load)
const maintenance = useMaintenanceStore()
const toast = useToast()
const updating = ref(false)

async function maintain() {
  if (updating.value) return
  updating.value = true
  try {
    const result = await maintenance.refreshSpending()
    toast.add({ title: result.updated + ' members updated', color: 'success' })
    await load()
  } catch (error) {
    toast.add({ title: reportingFailure(error), color: 'error' })
  } finally {
    updating.value = false
  }
}
</script>
