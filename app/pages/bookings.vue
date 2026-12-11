<template>
  <MemberPortal
    v-if="user?.role === 'member'"
    v-slot="{ data }"
    title="My schedule"
    feature-heading
  >
    <MemberNextSession
      :data="data"
      schedule
    />

    <section
      v-if="data.sessions.length > 1"
      class="space-y-3"
    >
      <h2 class="font-headline text-3xl font-semibold">
        Later sessions
      </h2>

      <ul class="divide-y divide-default">
        <li
          v-for="session in data.sessions.slice(1)"
          :key="session.id"
          class="py-3"
        >
          <strong>{{ session.starts }}</strong>

          <p>{{ session.trainer }} · {{ session.branch }}</p>
        </li>
      </ul>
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
              {{ statusLabels[session.status] ?? session.status }}
            </p>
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
            :key="visit.entered + visit.branch"
            class="space-y-1 py-3"
          >
            <strong>{{ visit.branch }}</strong>

            <p>Entry · {{ visit.entered }}</p>

            <p>{{ visit.exited ? 'Exit · ' + visit.exited : 'Checked in' }}</p>
          </li>
        </ul>
      </section>
    </section>
  </MemberPortal>

  <StaffWorkspace
    v-else
    title="Bookings"
    to="/dashboard"
    action="Back to dashboard"
  />
</template>

<script setup lang="ts">
const { user } = useUserSession()

const statusLabels: Record<string, string> = {
  'Đã đặt': 'Booked',
  'Đã hoàn thành': 'Completed',
  'Hủy': 'Cancelled'
}
</script>
