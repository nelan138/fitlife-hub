<template>
  <NuxtLayout
    name="staff"
    title="Member follow-up"
  >
    <form
      class="club-form"
      novalidate
      @submit.prevent="apply"
    >
      <BranchIdField v-model="branchId" />

      <UFormField
        label="Expiring within (days)"
        required
      >
        <UInput
          :model-value="expiring"
          type="number"
          class="w-full"
          min="0"
          max="2147483647"
          required
          @update:model-value="expiring = String($event)"
        />
      </UFormField>

      <UFormField
        label="Absent for more than (days)"
        required
      >
        <UInput
          :model-value="absent"
          type="number"
          class="w-full"
          min="0"
          max="2147483647"
          required
          @update:model-value="absent = String($event)"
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
        :empty="expiringMemberships.length ? undefined : 'No memberships expire in this window. Try a longer period.'"
      >
        <tr
          v-for="row in expiringMemberships"
          :key="row.MaHV + '-' + row.NgayHetHan"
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
        :empty="data.inactive.length ? undefined : 'No members match this absence threshold. Try fewer days.'"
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
import { followUpQuery } from '#shared/club-input'

definePageMeta({
  key: function (route) {
    return route.path + JSON.stringify(route.query)
  },
  middleware: 'authorization',
  roles: ['manager', 'reception'],
  staffLink: { label: 'Member follow-up', icon: 'i-lucide-phone' }
})

const filters = usePageFilters()
const toast = useToast()
const store = useReportStore()
const branch = filters.read('branchId')
const branchId = ref(/^\d+$/.test(branch) ? Number(branch) : undefined)
const expiring = ref(filters.read('expiring', '7'))
const absent = ref(filters.read('absent', '30'))

const days = computed(function () {
  return { expiringDays: String(expiring.value), absentDays: String(absent.value) }
})

const filterError = computed(function () {
  if (!validBranchId(branchId.value)) return 'Enter a whole branch ID from 1 to 2,147,483,647.'
  if (!followUpQuery.safeParse(days.value).success) return 'Enter both day counts as whole numbers of zero or more.'
  return ''
})

const { data, loading, load } = useReportRequest(function () {
  return store.followUp(Number(branchId.value), days.value)
})

const expiringMemberships = computed(function () {
  if (!data.value) return []

  const seen = new Set<string>()
  return data.value.expiring.filter(function (row) {
    const key = row.MaHV + '-' + row.NgayHetHan
    if (seen.has(key)) return false

    seen.add(key)
    return true
  })
})

async function apply() {
  if (filterError.value) return toast.add({ title: filterError.value, color: 'error' })

  const values = { branchId: branchId.value, expiring: expiring.value, absent: absent.value }
  if (filters.matches(values)) await load()
  else await filters.update(values)
}

onMounted(function () {
  if (!branch) return
  if (filterError.value) toast.add({ title: filterError.value, color: 'error' })
  else void load()
})
</script>
