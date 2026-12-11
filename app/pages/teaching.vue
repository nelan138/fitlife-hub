<template>
  <StaffPortal title="Teaching schedule">
    <div class="flex flex-wrap items-end gap-3">
      <label class="club-field">
        Date
        <input
          v-model="day"
          type="date"
          aria-describedby="teaching-filter"
        >
      </label>

      <UButton
        v-if="day"
        label="Show all booked sessions"
        variant="outline"
        color="neutral"
        @click="day = ''"
      />

      <UButton
        label="Refresh"
        variant="outline"
        color="neutral"
        icon="i-lucide-refresh-cw"
        :loading="pending"
        @click="refresh()"
      />
    </div>

    <p
      id="teaching-filter"
      class="text-sm text-muted"
    >
      {{ day ? 'Showing all your sessions on this date.' : 'Showing your booked sessions. Select a date to see completed or cancelled sessions.' }}
    </p>

    <UAlert
      v-if="notice"
      :color="failed ? 'error' : 'success'"
      variant="subtle"
      :icon="failed ? 'i-lucide-circle-alert' : 'i-lucide-circle-check'"
      :title="notice"
      role="status"
    />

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
      Loading your schedule…
    </p>

    <div
      v-else-if="sessions?.length"
      class="club-table-wrap"
    >
      <table class="club-table">
        <caption class="sr-only">
          Assigned training sessions
        </caption>

        <thead>
          <tr>
            <th>Start time</th>

            <th>Member</th>

            <th>Branch</th>

            <th>Status</th>

            <th>Member rating</th>

            <th><span class="sr-only">Session actions</span></th>
          </tr>
        </thead>

        <tbody>
          <tr
            v-for="session in sessions"
            :key="session.id"
          >
            <td>{{ session.starts }}</td>

            <td>{{ session.member }}</td>

            <td>{{ session.branch }}</td>

            <td>{{ sessionStatus[session.status] }}</td>

            <td>{{ session.rating !== null ? session.rating + ' / 5' : session.status === 'Đã hoàn thành' ? 'Awaiting rating' : '—' }}</td>

            <td>
              <UButton
                v-if="session.canComplete"
                label="Mark complete"
                variant="outline"
                :aria-label="'Mark session on ' + session.starts + ' with ' + session.member + ' complete'"
                :disabled="busyId !== null"
                :loading="busyId === session.id"
                @click="complete(session.id)"
              />
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <p
      v-else
      class="text-muted"
    >
      No assigned sessions in this view.
    </p>
  </StaffPortal>
</template>

<script setup lang="ts">
import { commerceFailure } from '~/utils/commerce'

definePageMeta({
  middleware: 'authorization',
  roles: ['trainer'],
  staffLink: { label: 'Teaching schedule', icon: 'i-lucide-calendar-days' }
})

const { user } = useUserSession()
const training = useTrainingStore()
const day = ref('')
const busyId = ref<number | null>(null)
const notice = ref('')
const failed = ref(false)
const { data: sessions, error, pending, refresh } = await useAsyncData('trainer-schedule-' + user.value?.profileId,
  () => training.schedule(user.value!.profileId, day.value || undefined), { watch: [day] })

async function complete(id: number) {
  if (busyId.value !== null) return
  busyId.value = id
  notice.value = ''
  try {
    await training.complete(id)
    failed.value = false
    notice.value = 'Session marked complete.'
  } catch (error) {
    failed.value = true
    notice.value = commerceFailure(error)
  } finally {
    await refresh()
    busyId.value = null
  }
}
</script>
