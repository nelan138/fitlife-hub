<template>
  <NuxtLayout name="staff" title="Member bookings">
    <section class="club-panel">
      <ClubMemberPicker @select="memberId = $event" />
    </section>

    <template v-if="memberId">
      <section class="space-y-4">
        <h2 class="font-headline text-2xl">
          Upcoming sessions at this branch
        </h2>

        <p
          v-if="status === 'pending'"
          role="status"
        >
          Loading bookings…
        </p>

        <UAlert
          v-else-if="error"
          color="error"
          variant="subtle"
          icon="i-lucide-circle-alert"
          :title="commerceFailure(error)"
          :actions="[{ label: 'Try again', onClick: () => refresh() }]"
        />

        <TrainingReservations
          v-else
          :key="memberId"
          :sessions="bookings ?? []"
          :busy="busy"
          @cancel="cancel"
        />
      </section>

      <TrainingBooking
        :key="memberId"
        :member-id="memberId"
        @booked="refresh()"
      />
    </template>
  </NuxtLayout>
</template>

<script setup lang="ts">
import type { UpcomingBooking } from '#shared/types/training'
import { commerceFailure } from '~/utils/commerce'

definePageMeta({
  middleware: 'authorization',
  roles: ['reception'],
  staffLink: { label: 'PT bookings', icon: 'i-lucide-calendar-days' }
})

const { user } = useUserSession()
const training = useTrainingStore()
const memberId = ref<number | null>(null)
const { data: bookings, error, status, refresh } = await useAsyncData(
  'reception-bookings-' + user.value?.profileId,
  (_, { signal }): Promise<UpcomingBooking[]> => memberId.value
    ? training.bookings(memberId.value, signal)
    : Promise.resolve([]),
  { watch: [memberId] }
)

async function refreshBookings() {
  await Promise.all([
    refresh(),
    refreshNuxtData('training-availability-reception-' + user.value?.profileId + '-' + memberId.value)
  ])
}

const { busy, run } = useClubAction()
async function cancel(id: number) {
  const member = memberId.value
  if (!member) return
  await run(async function () {
    await training.cancel(member, id)
    await refreshBookings()
  }, 'Booking cancelled.')
}
</script>
