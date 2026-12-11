<template>
  <StaffPortal title="Member bookings">
    <section class="club-panel">
      <ClubMemberPicker v-model="member" />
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
          :member-id="memberId"
          @changed="afterCancellation"
        />
      </section>

      <TrainingBookingForm
        :key="memberId"
        :member-id="memberId"
        @booked="refresh()"
      />
    </template>
  </StaffPortal>
</template>

<script setup lang="ts">
import type { MemberMatch } from '#shared/types/member-record'
import type { TrainingBooking } from '#shared/types/training'
import { commerceFailure } from '~/utils/commerce'

definePageMeta({
  middleware: 'authorization',
  roles: ['reception'],
  staffLink: { label: 'PT bookings', icon: 'i-lucide-calendar-days' }
})

const { user } = useUserSession()
const member = ref<MemberMatch | null>(null)
const memberId = computed(() => member.value?.id ?? null)
const request = useRequestFetch()
const { data: bookings, error, status, refresh } = await useAsyncData(
  'reception-bookings-' + user.value?.profileId,
  (_, { signal }): Promise<TrainingBooking[]> => memberId.value
    ? request('/api/training/bookings', { query: { memberId: memberId.value }, signal })
    : Promise.resolve([]),
  { watch: [memberId] }
)

async function afterCancellation() {
  await Promise.all([
    refresh(),
    refreshNuxtData('training-availability-reception-' + user.value?.profileId + '-' + memberId.value)
  ])
}
</script>
