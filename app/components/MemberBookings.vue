<template>
  <div class="space-y-10 lg:space-y-16">
    <section
      id="bookings"
      tabindex="-1"
      class="space-y-3"
    >
      <div class="flex flex-wrap items-center justify-between gap-3">
        <h2 class="font-headline text-3xl font-semibold">
          My bookings
        </h2>

        <UButton
          :label="bookingOpen ? 'Close booking form' : 'Book a PT session'"
          :icon="bookingOpen ? 'i-lucide-x' : 'i-lucide-calendar-plus'"
          color="neutral"
          @click="bookingOpen = !bookingOpen"
        />
      </div>

      <TrainingReservations
        :sessions="sessions"
        :cancelling-id="cancellingId"
        :busy="busy"
        @cancel="cancel"
      />

      <TrainingBooking
        v-if="bookingOpen"
        id="member-booking-form"
        @booked="refreshDashboard"
      />
    </section>

    <section
      id="history"
      class="grid items-start gap-6 md:grid-cols-2"
    >
      <section class="space-y-4 border-t border-default pt-5">
        <h2 class="flex items-center gap-3 pb-2 font-headline text-2xl font-semibold">
          <UIcon
            name="i-lucide-calendar-check"
            class="size-6 shrink-0 text-primary"
          />

          Recent PT sessions
        </h2>

        <p
          v-if="!history.length"
          class="text-muted"
        >
          No past sessions on record. Book a session above to get started.
        </p>

        <ul
          v-else
          class="divide-y divide-default"
        >
          <li
            v-for="session in history"
            :key="session.id"
            class="space-y-1 py-3"
          >
            <strong>{{ session.starts }}</strong>

            <p>{{ session.trainer }} · {{ session.branch }}</p>

            <p class="text-muted">
              {{ sessionStatus[session.status] ?? session.status }}
            </p>

            <TrainingSessionRating
              v-if="session.status === 'Đã hoàn thành'"
              :busy="busy"
              :saving="ratingId === session.id"
              :rating="session.rating"
              @submit="rate(session.id, $event)"
            />
          </li>
        </ul>
      </section>

      <section class="space-y-4 border-t border-default pt-5">
        <h2 class="flex items-center gap-3 pb-2 font-headline text-2xl font-semibold">
          <UIcon
            name="i-lucide-scan-line"
            class="size-6 shrink-0 text-primary"
          />

          Recent club visits
        </h2>

        <p
          v-if="!visits.length"
          class="text-muted"
        >
          No visits on record. Use your gate pass to check in.
        </p>

        <ul
          v-else
          class="divide-y divide-default"
        >
          <li
            v-for="visit in visits"
            :key="visit.entered + visit.branchId"
            class="space-y-1 py-3"
          >
            <strong>{{ visit.branch }}</strong>

            <p>Entry · {{ visit.entered.slice(0, 19) }}</p>

            <p>{{ visit.exited ? 'Exit · ' + visit.exited.slice(0, 19) : 'Checked in' }}</p>
          </li>
        </ul>
      </section>
    </section>
  </div>
</template>

<script setup lang="ts">
import type { MemberDashboardData } from '#shared/types/member-dashboard'

const props = defineProps<{
  memberId: number
  sessions: MemberDashboardData['sessions']
  history: MemberDashboardData['history']
  visits: MemberDashboardData['visits']
}>()

const training = useTrainingStore()
const { busy, run } = useClubAction()
const cancellingId = ref<number | null>(null)
const ratingId = ref<number | null>(null)
const bookingOpen = ref(false)

function refreshDashboard() {
  return refreshNuxtData('member-dashboard-' + props.memberId)
}

function refreshBookings() {
  return refreshNuxtData([
    'member-dashboard-' + props.memberId,
    'training-availability-member-' + props.memberId + '-own'
  ])
}

async function cancel(id: number) {
  const member = props.memberId
  if (!member || busy.value) return

  cancellingId.value = id
  await run(async function () {
    await training.cancel(member, id)
    await refreshBookings()
  }, 'Booking cancelled.')
  cancellingId.value = null
}

async function rate(id: number, score: number) {
  if (busy.value) return

  ratingId.value = id
  await run(async function () {
    await training.rate(props.memberId, id, score)
    await refreshDashboard()
  }, 'Rating saved.')
  ratingId.value = null
}
</script>
