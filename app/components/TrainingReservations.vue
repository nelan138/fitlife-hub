<template>
  <section
    aria-label="Upcoming bookings"
    class="space-y-3"
  >
    <p
      v-if="!sessions.length"
      class="text-muted"
    >
      No upcoming PT sessions.
    </p>

    <ul
      v-else
      class="divide-y divide-default border-y border-default"
    >
      <li
        v-for="session in sessions"
        :key="session.id"
        class="flex flex-wrap items-center justify-between gap-3 py-3"
      >
        <div>
          <strong>{{ session.starts }}</strong>

          <p>{{ session.trainer }} · {{ session.branch }}</p>
        </div>

        <UButton
          label="Cancel session"
          variant="outline"
          color="neutral"
          :aria-label="'Cancel session on ' + session.starts + ' with ' + session.trainer"
          :disabled="busyId !== null"
          :loading="busyId === session.id"
          @click="cancel(session.id)"
        />
      </li>
    </ul>

    <UAlert
      v-if="notice"
      :color="failed ? 'error' : 'success'"
      variant="subtle"
      :icon="failed ? 'i-lucide-circle-alert' : 'i-lucide-circle-check'"
      :title="notice"
      role="status"
    />
  </section>
</template>

<script setup lang="ts">
import type { UpcomingBooking } from '#shared/types/training'
import { commerceFailure } from '~/utils/commerce'

const props = defineProps<{ sessions: UpcomingBooking[], memberId?: number }>()
const training = useTrainingStore()
const emit = defineEmits<{ changed: [] }>()
const { user } = useUserSession()
const busyId = ref<number | null>(null)
const failed = ref(false)
const notice = ref('')

async function cancel(id: number) {
  if (busyId.value !== null) return
  busyId.value = id
  notice.value = ''
  try {
    await training.cancel(props.memberId ?? user.value!.profileId, id)
    failed.value = false
    notice.value = 'Booking cancelled. The session credit is available on the PT plan.'
  } catch (error) {
    failed.value = true
    notice.value = commerceFailure(error)
  } finally {
    emit('changed')
    busyId.value = null
  }
}
</script>
