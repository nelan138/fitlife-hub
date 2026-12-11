<template>
  <p
    v-if="rating !== null"
    class="text-sm font-medium"
  >
    Your rating · {{ rating }}/5
  </p>

  <form
    v-else
    class="flex flex-wrap items-end gap-2"
    @submit.prevent="submit"
  >
    <label class="club-field">
      Rate this session
      <select
        v-model="score"
        required
        :disabled="busy"
      >
        <option
          value=""
          disabled
        >Choose a score</option>

        <option
          v-for="value in 5"
          :key="value"
          :value="value"
        >{{ value }} / 5</option>
      </select>
    </label>

    <UButton
      type="submit"
      label="Submit rating"
      variant="outline"
      color="neutral"
      :disabled="!score"
      :loading="busy"
    />
  </form>

  <p
    v-if="failure"
    class="text-sm text-error"
    role="alert"
  >
    {{ failure }}
  </p>
</template>

<script setup lang="ts">
import { commerceFailure } from '~/utils/commerce'

const props = defineProps<{ bookingId: number, rating: number | null }>()
const emit = defineEmits<{ rated: [] }>()
const score = ref<number | ''>('')
const busy = ref(false)
const failure = ref('')

async function submit() {
  if (!score.value || busy.value) return
  busy.value = true
  failure.value = ''
  try {
    await $fetch('/api/training/bookings/' + props.bookingId + '/rate', { method: 'POST', body: { rating: score.value } })
    emit('rated')
  } catch (error) {
    failure.value = commerceFailure(error)
  } finally {
    busy.value = false
  }
}
</script>
