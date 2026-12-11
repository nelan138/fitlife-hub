<template>
  <NuxtLayout
    name="staff"
    title="Branch reports"
  >
    <form
      class="club-form"
      @submit.prevent="apply"
    >
      <BranchIdField v-model="branchId" />

      <ReportDateFields
        v-model:from="from"
        v-model:to="to"
      />

      <UFormField
        label="Occupancy date"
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
        label="View branch report"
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
        Net revenue · {{ reportingMoney(data.revenue[0]?.DoanhThu ?? 0) }}
      </p>

      <ReportingTable
        title="Best-selling plans"
        :columns="['Plan', 'Sales']"
        :empty="data.sales.plans.length ? undefined : 'No matching records.'"
      >
        <tr
          v-for="row in data.sales.plans"
          :key="row.MaGoi"
        >
          <td>{{ row.TenGoi }}</td>

          <td>{{ row.SoLuongBan }}</td>
        </tr>
      </ReportingTable>

      <ReportingTable
        title="Best-selling products"
        :columns="['Product', 'Units sold']"
        :empty="data.sales.products.length ? undefined : 'No matching records.'"
      >
        <tr
          v-for="row in data.sales.products"
          :key="row.MaSP"
        >
          <td>{{ row.TenSP }}</td>

          <td>{{ row.SoLuongBan }}</td>
        </tr>
      </ReportingTable>

      <ReportingTable
        title="Occupancy by hour"
        :columns="['Hour', 'Members', 'Occupancy']"
        :empty="data.occupancy.length ? undefined : 'No matching records.'"
      >
        <tr
          v-for="row in data.occupancy"
          :key="row.KhungGio"
        >
          <td>{{ row.KhungGio }}:00</td>

          <td>{{ row.SoHoiVien }}</td>

          <td>{{ row.TyLeLapDay }}%</td>
        </tr>
      </ReportingTable>

      <ReportingTable
        title="Trainer performance"
        :columns="['Trainer', 'Sessions', 'Average rating']"
        :empty="data.trainers.length ? undefined : 'No matching records.'"
      >
        <tr
          v-for="row in data.trainers"
          :key="row.MaNV"
        >
          <td>{{ row.HoTen }}</td>

          <td>{{ row.SoBuoiDay }}</td>

          <td>{{ row.DiemTrungBinh ?? '—' }}</td>
        </tr>
      </ReportingTable>
    </div>
  </NuxtLayout>
</template>

<script setup lang="ts">
definePageMeta({
  key: route => route.path + JSON.stringify(route.query),
  middleware: 'authorization',
  roles: ['manager'],
  staffLink: { label: 'Branch overview', icon: 'i-lucide-chart-column' }
})

const filters = usePageFilters()
const store = useReportStore()
const to = ref(filters.read('to', reportingToday()))
const from = ref(filters.read('from', to.value.slice(0, 8) + '01'))
const date = ref(filters.read('date', to.value))
const branch = Number(filters.read('branchId'))
const branchId = ref(Number.isInteger(branch) && branch > 0 && branch <= 2147483647 ? branch : undefined)
const { data, loading, load } = useReportRequest(() => store.branch(Number(branchId.value), date.value, { from: from.value, to: to.value }))

async function apply() {
  const values = { branchId: branchId.value, date: date.value, from: from.value, to: to.value }
  if (Object.entries(values).every(([key, value]) => filters.read(key) === String(value))) await load()
  else await filters.update(values)
}

onMounted(() => {
  if (branchId.value) void load()
})
</script>
