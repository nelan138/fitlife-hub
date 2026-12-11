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
          class="rounded-full"
          aria-controls="member-booking-form"
          :aria-expanded="bookingOpen"
          @click="bookingOpen = !bookingOpen"
        />
      </div>

      <TrainingReservations
        :sessions="data.sessions"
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
          v-if="!data.history.length"
          class="text-muted"
        >
          No past sessions on record.
        </p>

        <ul
          v-else
          class="divide-y divide-default"
        >
          <li
            v-for="session in data.history"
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
          v-if="!data.visits.length"
          class="text-muted"
        >
          No visits on record.
        </p>

        <ul
          v-else
          class="divide-y divide-default"
        >
          <li
            v-for="visit in data.visits"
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

const props = defineProps<{ data: MemberDashboardData }>()
const bookingOpen = ref(false)

function refreshDashboard() {
  return refreshNuxtData('member-dashboard-' + props.data.member.id)
}

function refreshBookings() {
  return refreshNuxtData([
    'member-dashboard-' + props.data.member.id,
    'training-availability-member-' + props.data.member.id + '-own'
  ])
}

const { busy, run } = useClubAction()
async function cancel(id: number) {
  const member = props.data.member.id
  if (!member) return
  await run(async function () {
    await training.cancel(member, id)
    await refreshBookings()
  }, 'Booking cancelled.')
}
const training = useTrainingStore()

async function rate(id: number, score: number) {
  await run(async function () {
    await training.rate(props.data.member.id, id, score)
    await refreshDashboard()
  }, 'Rating saved.')
}
</script>
