<template>
  <NuxtLayout
    name="staff"
    title="Company reports"
  >
    <form
      class="club-form"
      novalidate
      @submit.prevent="apply"
    >
      <ReportDateFields
        v-model:from="from"
        v-model:to="to"
      />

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
      <p class="font-headline text-xl font-semibold">
        Net revenue · {{ reportingMoney(total) }}
      </p>

      <ReportingTable
        title="Branch comparison"
        :columns="['Branch', 'Revenue']"
        :numeric-columns="['Revenue']"
        :empty="data.branches.length ? undefined : 'No revenue records. Try another date range.'"
      >
        <tr
          v-for="row in data.branches"
          :key="row.MaCN"
        >
          <td>{{ row.TenCN }}</td>

          <td class="numeric">
            {{ reportingMoney(row.DoanhThu) }}
          </td>
        </tr>
      </ReportingTable>

      <ReportingTable
        title="Leading plans in the past six months"
        :columns="['Plan', 'Revenue']"
        :numeric-columns="['Revenue']"
        :empty="data.plans.length ? undefined : 'No plans were sold in the last six months.'"
      >
        <tr
          v-for="row in data.plans"
          :key="row.TenGoi"
        >
          <td>{{ row.TenGoi }}</td>

          <td class="numeric">
            {{ reportingMoney(row.DoanhThu) }}
          </td>
        </tr>
      </ReportingTable>

      <ReportingTable
        title="Current membership tiers"
        :columns="['Tier', 'Members', 'Share']"
        :numeric-columns="['Members', 'Share']"
        :empty="data.tiers.length ? undefined : 'No membership tiers have been assigned.'"
      >
        <tr
          v-for="row in data.tiers"
          :key="row.Hang"
        >
          <td>{{ row.Hang }}</td>

          <td class="numeric">
            {{ row.SoHoiVien }}
          </td>

          <td class="numeric">
            {{ row.TyLe }}%
          </td>
        </tr>
      </ReportingTable>
    </div>

    <MaintenancePanel
      title="Membership maintenance"
      description="Recalculate 12-month spending and membership tiers for all members."
      action="Refresh spending and tiers"
      :busy="updating"
      @run="maintain"
    />
  </NuxtLayout>
</template>

<script setup lang="ts">
definePageMeta({
  key: function (route) {
    return route.path + JSON.stringify(route.query)
  },
  middleware: 'authorization',
  roles: ['executive'],
  staffLink: { label: 'Company overview', icon: 'i-lucide-chart-column' }
})

const filters = usePageFilters()
const store = useReportStore()
const to = ref(filters.read('to', reportingToday()))
const from = ref(filters.read('from', to.value.slice(0, 8) + '01'))

const filterError = computed(function () {
  if (!validReportPeriod(from.value, to.value)) return 'Choose valid dates with the start on or before the end.'
  return ''
})

const { data, loading, load } = useReportRequest(function () {
  return store.company({ from: from.value, to: to.value })
})

const total = computed(function () {
  return data.value?.branches.reduce(function (sum, row) {
    return sum + row.DoanhThu
  }, 0) ?? 0
})

const maintenance = useMaintenanceStore()
const toast = useToast()
const updating = ref(false)

async function maintain() {
  if (updating.value) return
  updating.value = true
  try {
    const result = await maintenance.refreshSpending()
    toast.add({ title: result.updated + ' members updated', color: 'success' })
    if (!filterError.value) await load()
  } catch (error) {
    toast.add({ title: reportingFailure(error), color: 'error' })
  } finally {
    updating.value = false
  }
}

async function apply() {
  if (filterError.value) return toast.add({ title: filterError.value, color: 'error' })

  const values = { from: from.value, to: to.value }
  if (filters.matches(values)) await load()
  else await filters.update(values)
}

onMounted(function () {
  if (filterError.value) toast.add({ title: filterError.value, color: 'error' })
  else void load()
})
</script>
