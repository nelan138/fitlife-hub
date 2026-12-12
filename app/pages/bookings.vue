<template>
  <NuxtLayout
    name="staff"
    title="Member bookings"
  >
    <section class="club-panel">
      <ClubMemberPicker @select="memberId = $event" />
    </section>

    <template v-if="memberId">
      <ClubSection
        title="Upcoming sessions at this branch"
        class="space-y-4"
      >
        <USkeleton
          v-if="status === 'pending'"
          class="h-32 rounded-2xl"
        />

        <UButton
          v-else-if="error"
          label="Try again"
          variant="outline"
          @click="refresh()"
        />

        <TrainingReservations
          v-else
          :key="memberId"
          :sessions="bookings ?? []"
          :cancelling-id="cancellingId"
          :busy="busy"
          @cancel="cancel"
        />
      </ClubSection>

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

definePageMeta({
  middleware: 'authorization',
  roles: ['reception'],
  staffLink: { label: 'PT bookings', icon: 'i-lucide-calendar-days' }
})

const { user } = useUserSession()
const training = useTrainingStore()
const memberId = ref<number | null>(null)
const { data: bookings, error, status, refresh } = await usePageData(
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
const cancellingId = ref<number | null>(null)
async function cancel(id: number) {
  const member = memberId.value
  if (!member || busy.value) return

  cancellingId.value = id
  await run(async function () {
    await training.cancel(member, id)
    await refreshBookings()
  }, 'Booking cancelled.')
  cancellingId.value = null
}
</script>
