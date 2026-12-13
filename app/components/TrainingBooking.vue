<template>
  <section>
    <TrainingBookingForm
      v-if="context"
      :context="context"
      :member-id="subject"
      :availability="availability"
      :loading="status === 'pending'"
      :saving="busy"
      @invalid="toast.add({ title: $event, color: 'error' })"
      @search="search"
      @submit="book"
    />

    <UButton
      v-else-if="error"
      label="Reload branches"
      @click="refresh()"
    />

    <USkeleton
      v-else
      class="h-40 rounded-3xl"
    />

    <UButton
      v-if="slotError"
      label="Reload available sessions"
      @click="loadSlots()"
    />
  </section>
</template>

<script setup lang="ts">
const props = defineProps<{ memberId?: number }>()
const emit = defineEmits<{ booked: [] }>()
const { user } = useUserSession()
const training = useTrainingStore()
const availableSessions = useTrainingAvailability()
const toast = useToast()
const actor = user.value!.role + '-' + user.value!.profileId

const subject = computed(function () {
  return props.memberId ?? user.value!.profileId
})

const { busy, run } = useClubAction()
const { data: context, error, refresh } = await usePageData('training-branches-' + actor, training.branches)
const filter = ref<{ id: number, date: string }>()

const { data: availability, error: slotError, status, refresh: loadSlots } = await usePageData(
  'training-availability-' + actor + '-' + (props.memberId ?? 'own'),
  async function (_, { signal }) {
    const branch = filter.value
      ? context.value?.branches.find(function (item) {
          return item.id === filter.value!.id
        })
      : context.value?.branches[0]
    const date = filter.value?.date ?? context.value?.today
    if (!branch || !date) return { slots: [], plans: [] }
    return availableSessions(subject.value, branch, date, signal)
  }, { watch: [filter, context] })

function search(id: number, date: string) {
  filter.value = { id, date }
}

function book(input: BookingRequest) {
  return run(async function () {
    await training.book(input)
    emit('booked')
    await loadSlots()
  }, 'PT session booked.')
}
</script>
