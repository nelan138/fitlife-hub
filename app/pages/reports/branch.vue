<template>
  <StaffPortal title="Branch reports">
    <form
      class="club-form"
      @submit.prevent="load"
    >
      <BranchIdField v-model="branchId" />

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
  </StaffPortal>
</template>

<script setup lang="ts">
definePageMeta({
  middleware: 'authorization',
  roles: ['manager'],
  staffLink: { label: 'Branch overview', icon: 'i-lucide-chart-column' }
})

const store = useReportStore()
const to = ref(reportingToday())
const from = ref(to.value.slice(0, 8) + '01')
const date = ref(to.value)
const branchId = ref<number>()
const { data, loading, load } = useReportRequest(() => store.branch(Number(branchId.value), date.value, { from: from.value, to: to.value }))
</script>
