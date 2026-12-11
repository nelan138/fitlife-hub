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
          :disabled="busy"
          @click="emit('cancel', session.id)"
        />
      </li>
    </ul>

  </section>
</template>

<script setup lang="ts">
import type { UpcomingBooking } from '#shared/types/training'

defineProps<{ sessions: UpcomingBooking[], busy: boolean }>()
const emit = defineEmits<{ cancel: [id: number] }>()
</script>
