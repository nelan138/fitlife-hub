<template>
  <StaffPortal title="Member follow-up">
    <form
      class="club-form max-w-3xl lg:grid-cols-[1fr_1fr_auto]"
      @submit.prevent="criteria = { expiryDays, inactiveDays }"
    >
      <label class="club-field">
        <span>Expiring within (days)</span>

        <input
          v-model.number="expiryDays"
          type="number"
          min="0"
          max="2147483647"
          step="1"
          required
        >
      </label>

      <label class="club-field">
        <span>Absent for more than (days)</span>

        <input
          v-model.number="inactiveDays"
          type="number"
          min="0"
          max="2147483647"
          step="1"
          required
        >
      </label>

      <button
        type="submit"
        class="club-button"
      >
        Update lists
      </button>
    </form>

    <ReportingError
      v-if="error"
      :error="error"
      @retry="refresh()"
    />

    <div
      v-else-if="data"
      :aria-busy="status === 'pending'"
      class="space-y-8"
    >
      <p class="text-sm font-semibold text-rose-accent">
        {{ data.branch }} · {{ reportingDateLabel(data.asOf) }}
      </p>

      <ReportingTable
        title="Expiring memberships"
        description="Members whose latest plan expiry at this branch falls within the selected window."
        :columns="['Member', 'Phone', 'Expiry date', 'Days left']"
        :empty="data.expiring.length ? undefined : 'No memberships expire in this window.'"
      >
        <tr
          v-for="member in data.expiring"
          :key="member.id"
        >
          <td>{{ member.name }} · #{{ member.id }}</td>

          <td>
            <a
              :href="'tel:' + member.phone"
              class="underline underline-offset-2"
            >{{ member.phone }}</a>
          </td>

          <td>{{ reportingDateLabel(member.expires) }}</td>

          <td>{{ member.daysLeft }}</td>
        </tr>
      </ReportingTable>

      <ReportingTable
        title="Inactive members"
        description="Members with an active plan from this branch. The last visit includes check-ins at every FitLife branch."
        :columns="['Member', 'Phone', 'Last visit', 'Days away']"
        :empty="data.inactive.length ? undefined : 'No members match this inactivity window.'"
      >
        <tr
          v-for="member in data.inactive"
          :key="member.id"
        >
          <td>{{ member.name }} · #{{ member.id }}</td>

          <td>
            <a
              :href="'tel:' + member.phone"
              class="underline underline-offset-2"
            >{{ member.phone }}</a>
          </td>

          <td>{{ member.lastVisit ? reportingDateLabel(member.lastVisit) : 'Never checked in' }}</td>

          <td>{{ member.daysAway ?? '—' }}</td>
        </tr>
      </ReportingTable>
    </div>
  </StaffPortal>
</template>

<script setup lang="ts">
import type { FollowUpReport } from '#shared/types/reporting'

definePageMeta({
  middleware: 'authorization',
  roles: ['manager', 'reception'],
  staffLink: { label: 'Member follow-up', icon: 'i-lucide-phone' }
})

const expiryDays = ref(7)
const inactiveDays = ref(30)
const criteria = ref({ expiryDays: expiryDays.value, inactiveDays: inactiveDays.value })
const { user } = useUserSession()
const { data, error, refresh, status } = await useFetch<FollowUpReport>('/api/reporting/follow-up', {
  key: 'member-follow-up-' + user.value?.profileId,
  query: criteria
})
</script>
