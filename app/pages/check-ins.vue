<template>
  <StaffPortal title="Today’s check-ins">
    <div class="flex flex-wrap items-end justify-between gap-3">
      <div class="space-y-3">
        <p
          v-if="data"
          class="font-semibold"
        >
          {{ data.branch }} · {{ data.day }}
        </p>

        <label class="club-field">
          Entry hour
          <select v-model="hour">
            <option value="">All hours</option>

            <option
              v-for="start in 24"
              :key="start"
              :value="String(start - 1)"
            >
              {{ String(start - 1).padStart(2, '0') }}:00–{{ String(start).padStart(2, '0') }}:00
            </option>
          </select>
        </label>
      </div>

      <UButton
        label="Refresh"
        icon="i-lucide-refresh-cw"
        color="neutral"
        variant="outline"
        :loading="pending"
        @click="refresh()"
      />
    </div>

    <UAlert
      v-if="error"
      color="error"
      variant="subtle"
      icon="i-lucide-circle-alert"
      :title="commerceFailure(error)"
    />

    <p
      v-else-if="pending"
      role="status"
    >
      Loading visits…
    </p>

    <div
      v-else-if="data?.visits.length"
      class="club-table-wrap"
    >
      <table class="club-table">
        <caption class="sr-only">
          Today’s branch visits by entry time
        </caption>

        <thead>
          <tr>
            <th>Member</th>

            <th>Entry</th>

            <th>Exit</th>

            <th>Gate</th>
          </tr>
        </thead>

        <tbody>
          <tr
            v-for="visit in data.visits"
            :key="visit.entered + '-' + visit.memberId"
          >
            <td>
              <NuxtLink
                class="font-semibold underline"
                :to="'/members/' + visit.memberId"
              >
                {{ visit.member }}
              </NuxtLink>
            </td>

            <td>{{ visit.entered.slice(11, 19) }}</td>

            <td>{{ visit.exited?.slice(11, 19) ?? 'Checked in' }}</td>

            <td>{{ visit.gate }}</td>
          </tr>
        </tbody>
      </table>
    </div>

    <p
      v-else
      class="text-muted"
    >
      No visits in the selected hours today.
    </p>
  </StaffPortal>
</template>

<script setup lang="ts">
import { commerceFailure } from '~/utils/commerce'

definePageMeta({
  middleware: 'authorization',
  roles: ['reception', 'manager'],
  staffLink: { label: 'Check-ins', icon: 'i-lucide-scan-line' }
})

const { user } = useUserSession()
const hour = ref('')
const query = computed(() => ({ hour: hour.value || undefined }))
const { data, error, pending, refresh } = await useFetch('/api/training/visits', {
  key: 'branch-visits-' + user.value?.profileId, query
})
</script>
