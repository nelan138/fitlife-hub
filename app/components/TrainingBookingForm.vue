<template>
  <form
    class="club-panel space-y-5"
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
        <UFormField label="Branch">
          <USelect
            :model-value="branchId"
            :items="context.branches"
            value-key="id"
            label-key="name"
            :disabled="saving"
            @update:model-value="changeBranch"
          />
        </UFormField>

        <UFormField label="Session date">
          <UInput
            :model-value="day"
            type="date"
            :min="context.today"
            required
            @update:model-value="changeDate"
          />
        </UFormField>
      </div>

      <USkeleton
        v-if="loading && validDate"
        class="h-44 rounded-xl"
      />

      <template v-else-if="validDate && availability">
        <div
          v-if="trainers.length"
          class="space-y-4"
        >
          <UFormField label="Trainer">
            <USelect
              v-model="trainerId"
              :items="trainers"
              value-key="id"
              label-key="name"
              :disabled="saving"
            />
          </UFormField>

          <fieldset class="space-y-2">
            <legend class="font-semibold">
              Available start times · 60 minutes
            </legend>

            <div class="flex flex-wrap gap-2">
              <label
                v-for="slot in trainerSlots"
                :key="slot.slotHour"
                class="inline-flex min-h-11 cursor-pointer items-center rounded-full border border-default px-4 py-2 text-sm font-semibold tabular-nums has-checked:border-ink has-checked:bg-ink has-checked:text-white has-focus-visible:outline-2"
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
          No available sessions. Try another branch or date.
        </p>

        <UFormField
          v-if="planOptions.length"
          label="PT plan"
        >
          <USelect
            v-model="planKey"
            :items="planOptions"
            :ui="{ value: 'whitespace-normal wrap-anywhere text-left' }"
            :disabled="saving"
          />
        </UFormField>

        <p
          v-else
          class="text-muted"
        >
          No sessions remain on this date. Try another date or check the plan at reception.
        </p>

        <UButton
          type="submit"
          label="Confirm booking"
          icon="i-lucide-calendar-check"
          color="neutral"
          :loading="saving"
          :disabled="hour === null || !selectedPlan || !trainerSlots.length"
        />
      </template>
    </fieldset>
  </form>
</template>

<script setup lang="ts">
import { dateQuery } from '#shared/club-input'
import type { TrainingAvailability, TrainingContext, TrainingPlan } from '#shared/types/training'

const props = defineProps<{
  context: TrainingContext
  memberId: number
  availability?: TrainingAvailability | null
  loading: boolean
  saving: boolean
}>()

const emit = defineEmits<{
  invalid: [message: string]
  search: [branchId: number, date: string]
  submit: [request: BookingRequest]
}>()

const branchId = ref(props.context.branches[0]?.id)
const day = ref(props.context.today)
const preferredTrainer = ref<number>()
const hour = ref<number | null>(null)
const preferredPlan = ref('')

const validDate = computed(function () {
  return day.value >= props.context.today && dateQuery.safeParse({ date: day.value }).success
})

const trainers = computed(function () {
  const choices = new Map<number, string>()

  for (const slot of props.availability?.slots ?? []) choices.set(slot.trainerId, slot.trainer)

  return Array.from(choices, function ([id, name]) {
    return { id, name }
  })
})

const trainerId = computed({
  get() {
    const selected = trainers.value.find(function (item) {
      return item.id === preferredTrainer.value
    })

    return selected?.id ?? trainers.value[0]?.id
  },
  set(value: number | undefined) {
    if (value === trainerId.value) return
    preferredTrainer.value = value
    hour.value = null
  }
})

const trainerSlots = computed(function () {
  return props.availability?.slots.filter(function (slot) {
    return slot.trainerId === trainerId.value
  }) ?? []
})

function keyFor(item: TrainingPlan) {
  return item.invoiceId + '/' + item.planId
}

const planOptions = computed(function () {
  return props.availability?.plans.map(function (plan) {
    return {
      label: plan.name + ' · ' + plan.remaining + ' left · expires ' + plan.expires + ' · invoice #' + plan.invoiceId,
      value: keyFor(plan)
    }
  }) ?? []
})

const selectedPlan = computed(function () {
  return props.availability?.plans.find(function (item) {
    return keyFor(item) === preferredPlan.value
  }) ?? props.availability?.plans[0]
})

const planKey = computed({
  get() {
    return selectedPlan.value ? keyFor(selectedPlan.value) : ''
  },
  set(value: string) {
    preferredPlan.value = value
  }
})

function changeBranch(value: number) {
  if (value === branchId.value) return
  branchId.value = value
  search()
}

function changeDate(value: string) {
  if (value === day.value) return
  day.value = value
  search()
}

function search() {
  hour.value = null
  if (!validDate.value) return emit('invalid', 'Choose today or a later session date.')
  if (branchId.value) emit('search', branchId.value, day.value)
}

function book() {
  if (!validDate.value) return emit('invalid', 'Choose today or a later session date.')
  if (!branchId.value || !trainerId.value || !selectedPlan.value || props.loading || props.saving) return

  const slot = trainerSlots.value.find(function (item) {
    return item.slotHour === hour.value
  })

  if (!slot) return

  emit('submit', {
    memberId: props.memberId,
    branchId: branchId.value,
    trainerId: trainerId.value,
    startsAt: day.value + 'T' + String(slot.slotHour).padStart(2, '0') + ':00:00',
    planId: selectedPlan.value.planId,
    invoiceId: selectedPlan.value.invoiceId
  })

  hour.value = null
}
</script>
