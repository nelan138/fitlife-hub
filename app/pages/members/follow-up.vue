<template>
  <NuxtLayout name="staff" title="Member follow-up">
    <form
      class="club-form"
      @submit.prevent="load"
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
  middleware: 'authorization',
  roles: ['manager', 'reception'],
  staffLink: { label: 'Member follow-up', icon: 'i-lucide-phone' }
})

const store = useReportStore()
const branchId = ref<number>()
const expiring = ref(7)
const absent = ref(30)
const { data, loading, load } = useReportRequest(() => store.followUp(Number(branchId.value), {
  expiringDays: String(expiring.value), absentDays: String(absent.value)
}))
</script>
