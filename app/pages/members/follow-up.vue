<template>
  <NuxtLayout
    name="staff"
    title="Member follow-up"
  >
    <form
      class="club-form"
      @submit.prevent="apply"
    >
      <BranchIdField v-model="branchId" />

      <UFormField
        label="Expiring within (days)"
        required
      >
        <UInput
          v-model="expiring"
          type="number"
          min="0"
          max="2147483647"
          required
        />
      </UFormField>

      <UFormField
        label="Absent for more than (days)"
        required
      >
        <UInput
          v-model="absent"
          type="number"
          min="0"
          max="2147483647"
          required
        />
      </UFormField>

      <UButton
        type="submit"
        color="neutral"
        :loading="loading"
        label="Load follow-up lists"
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
      <ReportingTable
        title="Expiring memberships"
        :columns="['Member', 'Expiry date']"
        :empty="data.expiring.length ? undefined : 'No matching records.'"
      >
        <tr
          v-for="row in data.expiring"
          :key="row.MaHV + row.NgayHetHan"
        >
          <td>
            <NuxtLink
              :to="'/members/' + row.MaHV"
              class="underline"
            >Member #{{ row.MaHV }}</NuxtLink>
          </td>

          <td>{{ reportingDateLabel(row.NgayHetHan.slice(0, 10)) }}</td>
        </tr>
      </ReportingTable>

      <ReportingTable
        title="Inactive members"
        :columns="['Member', 'Last visit']"
        :empty="data.inactive.length ? undefined : 'No matching records.'"
      >
        <tr
          v-for="row in data.inactive"
          :key="row.MaHV"
        >
          <td>
            <NuxtLink
              :to="'/members/' + row.MaHV"
              class="underline"
            >Member #{{ row.MaHV }}</NuxtLink>
          </td>

          <td>{{ row.LanVaoCuoi ? reportingDateLabel(row.LanVaoCuoi.slice(0, 10)) : 'Never checked in' }}</td>
        </tr>
      </ReportingTable>
    </div>
  </NuxtLayout>
</template>

<script setup lang="ts">
definePageMeta({
  key: route => route.path + JSON.stringify(route.query),
  middleware: 'authorization',
  roles: ['manager', 'reception'],
  staffLink: { label: 'Member follow-up', icon: 'i-lucide-phone' }
})

const filters = usePageFilters()
const store = useReportStore()
const branch = Number(filters.read('branchId'))
const branchId = ref(Number.isInteger(branch) && branch > 0 && branch <= 2147483647 ? branch : undefined)
const expiring = ref(Number(filters.read('expiring', '7')))
const absent = ref(Number(filters.read('absent', '30')))
const { data, loading, load } = useReportRequest(() => store.followUp(Number(branchId.value), {
  expiringDays: String(expiring.value), absentDays: String(absent.value)
}))

async function apply() {
  const values = { branchId: branchId.value, expiring: expiring.value, absent: absent.value }
  if (Object.entries(values).every(([key, value]) => filters.read(key) === String(value))) await load()
  else await filters.update(values)
}

onMounted(() => {
  if (branchId.value) void load()
})
</script>
