<template>
  <form
    class="club-panel space-y-5"
    aria-label="Book a PT session"
    @submit.prevent="book"
  >
    <h3 class="font-headline text-xl font-semibold">
      Book a PT session
    </h3>

    <fieldset
      class="space-y-5"
      :disabled="saving"
    >
      <div class="club-form">
        <label class="club-field">
          Branch
          <select
            v-model="branchId"
            required
            @change="search"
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
            :value="day"
            type="date"
            :min="context?.today"
            required
            @input="changeDate"
          >
        </label>
      </div>

      <p
        v-if="loading"
        role="status"
        class="text-muted"
      >
        Finding available sessions…
      </p>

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
                  :name="'pt-hour-' + memberId"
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
  </form>
</template>

<script setup lang="ts">
import type { BookingRequest } from '#shared/types/club'
import type { TrainingAvailability, TrainingContext, TrainingPlan } from '#shared/types/training'

const props = defineProps<{
  context: TrainingContext
  memberId: number
  availability?: TrainingAvailability | null
  loading: boolean
  saving: boolean
}>()
const emit = defineEmits<{
  search: [branchId: number, date: string]
  submit: [request: BookingRequest]
}>()
const branchId = ref(props.context.branches[0]?.id)
const day = ref(props.context.today)
const preferredTrainer = ref<number>()
const hour = ref<number | null>(null)
const preferredPlan = ref('')
const trainers = computed(() => Array.from(new Map(props.availability?.slots.map(slot => [slot.trainerId, slot.trainer])).entries())
  .map(([id, name]) => ({ id, name })))
const trainerId = computed({
  get: () => trainers.value.find(item => item.id === preferredTrainer.value)?.id ?? trainers.value[0]?.id,
  set: (value: number | undefined) => { preferredTrainer.value = value }
})
const trainerSlots = computed(() => props.availability?.slots.filter(slot => slot.trainerId === trainerId.value) ?? [])
const selectedPlan = computed(() => props.availability?.plans.find(item => keyFor(item) === preferredPlan.value) ?? props.availability?.plans[0])
const planKey = computed({
  get: () => selectedPlan.value ? keyFor(selectedPlan.value) : '',
  set: (value: string) => { preferredPlan.value = value }
})

function keyFor(item: TrainingPlan) {
  return item.invoiceId + '/' + item.planId
}

function changeDate(event: Event) {
  day.value = (event.target as HTMLInputElement).value
  search()
}

function search() {
  hour.value = null
  if (branchId.value && day.value) emit('search', branchId.value, day.value)
}

function book() {
  if (!branchId.value || !trainerId.value || !selectedPlan.value || props.loading || props.saving) return
  if (!trainerSlots.value.some(slot => slot.slotHour === hour.value)) return
  emit('submit', { memberId: props.memberId, branchId: branchId.value, trainerId: trainerId.value,
    startsAt: day.value + 'T' + String(hour.value).padStart(2, '0') + ':00:00',
    planId: selectedPlan.value.planId, invoiceId: selectedPlan.value.invoiceId })
  hour.value = null
}
</script>
