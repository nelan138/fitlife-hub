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

</template>

<script setup lang="ts">
defineProps<{ rating: number | null, busy: boolean }>()
const emit = defineEmits<{ submit: [score: number] }>()
const score = ref<number | ''>('')

function submit() {
  if (typeof score.value === 'number' && Number.isInteger(score.value) && score.value >= 1 && score.value <= 5)
    emit('submit', score.value)
}
</script>
