<template>
  <NuxtLayout
    name="staff"
    title="Branch reports"
  >
    <form
      class="club-form"
      novalidate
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
          class="w-full"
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
      <p class="font-headline text-xl font-semibold">
        Net revenue · {{ data.revenue[0]?.DoanhThu == null ? '—' : reportingMoney(data.revenue[0].DoanhThu) }}
      </p>

      <ReportingTable
        title="Best-selling plans"
        :columns="['Plan', 'Sales']"
        :numeric-columns="['Sales']"
        :empty="data.sales.plans.length ? undefined : 'No plans sold. Try another date range.'"
      >
        <tr
          v-for="row in data.sales.plans"
          :key="row.MaGoi"
        >
          <td>{{ row.TenGoi }}</td>

          <td class="numeric">
            {{ row.SoLuongBan }}
          </td>
        </tr>
      </ReportingTable>

      <ReportingTable
        title="Best-selling products"
        :columns="['Product', 'Units sold']"
        :numeric-columns="['Units sold']"
        :empty="data.sales.products.length ? undefined : 'No products sold. Try another date range.'"
      >
        <tr
          v-for="row in data.sales.products"
          :key="row.MaSP"
        >
          <td>{{ row.TenSP }}</td>

          <td class="numeric">
            {{ row.SoLuongBan }}
          </td>
        </tr>
      </ReportingTable>

      <ReportingTable
        title="Occupancy by hour"
        :columns="['Hour', 'Members', 'Occupancy']"
        :numeric-columns="['Members', 'Occupancy']"
        :empty="data.occupancy.length ? undefined : 'No visits on this date. Try another occupancy date.'"
      >
        <tr
          v-for="row in data.occupancy"
          :key="row.KhungGio"
        >
          <td>{{ row.KhungGio }}:00</td>

          <td class="numeric">
            {{ row.SoHoiVien }}
          </td>

          <td class="numeric">
            {{ row.TyLeLapDay }}%
          </td>
        </tr>
      </ReportingTable>

      <ReportingTable
        title="Trainer performance"
        :columns="['Trainer', 'Sessions', 'Average rating']"
        :numeric-columns="['Sessions', 'Average rating']"
        :empty="data.trainers.length ? undefined : 'No trainer sessions. Try another date range.'"
      >
        <tr
          v-for="row in data.trainers"
          :key="row.MaNV"
        >
          <td>{{ row.HoTen }}</td>

          <td class="numeric">
            {{ row.SoBuoiDay }}
          </td>

          <td class="numeric">
            {{ row.DiemTrungBinh ?? '—' }}
          </td>
        </tr>
      </ReportingTable>
    </div>
  </NuxtLayout>
</template>

<script setup lang="ts">
import { dateQuery } from '#shared/club-input'

definePageMeta({
  key: route => route.path + JSON.stringify(route.query),
  middleware: 'authorization',
  roles: ['manager'],
  staffLink: { label: 'Branch overview', icon: 'i-lucide-chart-column' }
})

const filters = usePageFilters()
const toast = useToast()
const store = useReportStore()
const to = ref(filters.read('to', reportingToday()))
const from = ref(filters.read('from', to.value.slice(0, 8) + '01'))
const date = ref(filters.read('date', to.value))
const branch = filters.read('branchId')
const branchId = ref(/^\d+$/.test(branch) ? Number(branch) : undefined)

const filterError = computed(function () {
  if (!validBranchId(branchId.value)) return 'Enter a whole branch ID from 1 to 2,147,483,647.'
  if (!validReportPeriod(from.value, to.value)) return 'Choose valid dates with the start on or before the end.'
  if (date.value < '0001-01-01' || !dateQuery.safeParse({ date: date.value }).success) return 'Choose a valid occupancy date.'
  return ''
})

const { data, loading, load } = useReportRequest(() => store.branch(Number(branchId.value), date.value, { from: from.value, to: to.value }))

async function apply() {
  if (filterError.value) return toast.add({ title: filterError.value, color: 'error' })

  const values = { branchId: branchId.value, date: date.value, from: from.value, to: to.value }
  if (Object.entries(values).every(([key, value]) => filters.read(key) === String(value))) await load()
  else await filters.update(values)
}

onMounted(function () {
  if (!branch) return
  if (filterError.value) toast.add({ title: filterError.value, color: 'error' })
  else void load()
})
</script>
