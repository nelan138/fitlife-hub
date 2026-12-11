<template>
  <form
    class="club-panel space-y-5"
    aria-label="Book a PT session"
    @submit.prevent="book"
  >
    <h3 class="font-headline text-xl font-semibold">
      Book a PT session
    </h3>

    <UAlert
      v-if="branchError"
      color="error"
      variant="subtle"
      icon="i-lucide-circle-alert"
      title="The branch list could not be loaded."
      :actions="[{ label: 'Try again', onClick: () => reloadBranches() }]"
    />

    <fieldset
      v-else
      class="space-y-5"
      :disabled="saving"
    >
      <div class="club-form">
        <label class="club-field">
          Branch
          <select
            v-model="branchId"
            required
          >
            <option
              v-for="branch in context?.branches"
              :key="branch.id"
              :value="branch.id"
            >
              {{ branch.name }}
            </option>
          </select>
        </label>

        <label class="club-field">
          Session date
          <input
            v-model="day"
            type="date"
            :min="context?.today"
            required
          >
        </label>
      </div>

      <p
        v-if="status === 'pending'"
        role="status"
        class="text-muted"
      >
        Finding available sessions…
      </p>

      <UAlert
        v-else-if="loadError"
        color="error"
        variant="subtle"
        icon="i-lucide-circle-alert"
        :title="commerceFailure(loadError)"
        :actions="[{ label: 'Try again', onClick: () => reloadSlots() }]"
      />

      <template v-else-if="availability">
        <div
          v-if="trainers.length"
          class="space-y-4"
        >
          <label class="club-field">
            Trainer
            <select
              v-model="trainerId"
              required
              @change="hour = null"
            >
              <option
                v-for="trainer in trainers"
                :key="trainer.id"
                :value="trainer.id"
              >
                {{ trainer.name }}
              </option>
            </select>
          </label>

          <fieldset class="space-y-2">
            <legend class="font-semibold">
              Available start times · 60 minutes
            </legend>

            <div class="flex flex-wrap gap-2">
              <label
                v-for="slot in trainerSlots"
                :key="slot.slotHour"
                class="cursor-pointer rounded-full border border-default px-4 py-2 text-sm font-semibold tabular-nums has-checked:border-ink has-checked:bg-ink has-checked:text-white has-focus-visible:outline-2"
              >
                <input
                  v-model="hour"
                  type="radio"
                  :value="slot.slotHour"
                  :name="'pt-hour-' + actorKey"
                  required
                  class="sr-only"
                >

                {{ String(slot.slotHour).padStart(2, '0') }}:00
              </label>
            </div>
          </fieldset>
        </div>

        <p
          v-else
          class="text-muted"
        >
          No available sessions at this branch on the selected date.
        </p>

        <label
          v-if="availability.plans.length"
          class="club-field"
        >
          PT plan
          <select
            v-model="planKey"
            required
          >
            <option
              v-for="plan in availability.plans"
              :key="keyFor(plan)"
              :value="keyFor(plan)"
            >
              {{ plan.name }} · {{ plan.remaining }} left · expires {{ plan.expires }} · invoice #{{ plan.invoiceId }}
            </option>
          </select>
        </label>

        <p
          v-else
          class="text-muted"
        >
          No PT plan has sessions remaining on this date.
        </p>

        <UButton
          type="submit"
          label="Confirm booking"
          icon="i-lucide-calendar-check"
          class="rounded-full"
          :loading="saving"
          :disabled="hour === null || !selectedPlan || !trainerSlots.length"
        />
      </template>
    </fieldset>

    <UAlert
      v-if="notice"
      :color="failed ? 'error' : 'success'"
      variant="subtle"
      :icon="failed ? 'i-lucide-circle-alert' : 'i-lucide-circle-check'"
      :title="notice"
      role="status"
    />
  </form>
</template>

<script setup lang="ts">
import type { TrainingAvailability, TrainingPlan } from '#shared/types/training'
import { commerceFailure } from '~/utils/commerce'

const props = defineProps<{ memberId?: number }>()
const emit = defineEmits<{ booked: [] }>()
const { user } = useUserSession()
const training = useTrainingStore()
const actorKey = user.value?.role + '-' + user.value?.profileId
const { data: context, error: branchError, refresh: reloadBranches } = await useAsyncData('training-branches-' + actorKey, training.branches)

const branchId = ref<number>()
const selectedBranch = computed(() => context.value?.branches.find(item => item.id === branchId.value))
const day = ref('')
const trainerId = ref<number>()
const hour = ref<number | null>(null)
const planKey = ref('')
const saving = ref(false)
const notice = ref('')
const failed = ref(false)

watch(context, (value) => {
  if (!branchId.value) branchId.value = value?.branches[0]?.id
  if (!day.value && value) day.value = value.today
}, { immediate: true })

const { data: availability, error: loadError, status, refresh: reloadSlots } = await useAsyncData(
  'training-availability-' + actorKey + '-' + (props.memberId ?? 'own'),
  (_, { signal }): Promise<TrainingAvailability> => {
    if (!selectedBranch.value || !day.value) return Promise.resolve({ plans: [], slots: [] })
    return training.availability(props.memberId ?? user.value!.profileId, selectedBranch.value, day.value, signal)
  },
  { watch: [selectedBranch, day] }
)

const trainers = computed(() => Array.from(
  new Map(availability.value?.slots.map(slot => [slot.trainerId, { id: slot.trainerId, name: slot.trainer }])).values()
))
const trainerSlots = computed(() => availability.value?.slots.filter(slot => slot.trainerId === trainerId.value) ?? [])
const selectedPlan = computed(() => availability.value?.plans.find(plan => keyFor(plan) === planKey.value))

watch(availability, (value) => {
  if (!trainers.value.some(trainer => trainer.id === trainerId.value)) trainerId.value = trainers.value[0]?.id
  if (!selectedPlan.value) planKey.value = value?.plans[0] ? keyFor(value.plans[0]) : ''
  hour.value = null
}, { immediate: true })

watch([branchId, day], () => {
  notice.value = ''
  hour.value = null
})

function keyFor(plan: TrainingPlan) {
  return plan.invoiceId + '/' + plan.planId
}

async function book() {
  const plan = selectedPlan.value
  if (saving.value || !plan || hour.value === null || !trainerId.value || status.value !== 'success') return
  saving.value = true
  notice.value = ''
  const time = String(hour.value).padStart(2, '0') + ':00'
  try {
    await training.book({ memberId: props.memberId ?? user.value!.profileId, branchId: branchId.value!, trainerId: trainerId.value,
      startsAt: day.value + 'T' + time + ':00', planId: plan.planId, invoiceId: plan.invoiceId })
    failed.value = false
    notice.value = 'PT session booked for ' + day.value + ' at ' + time + '.'
    emit('booked')
  } catch (error) {
    failed.value = true
    notice.value = commerceFailure(error)
  } finally {
    await reloadSlots()
    saving.value = false
  }
}
</script>
