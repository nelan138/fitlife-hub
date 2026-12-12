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
    <UFormField label="Rate this session">
      <USelect
        v-model="score"
        placeholder="Choose a score"
        :items="ratings"
        :disabled="busy"
      />
    </UFormField>

    <UButton
      type="submit"
      label="Submit rating"
      variant="outline"
      color="neutral"
      :disabled="!score"
      :loading="saving"
    />
  </form>
</template>

<script setup lang="ts">
defineProps<{ rating: number | null, busy: boolean, saving: boolean }>()
const emit = defineEmits<{ submit: [score: number] }>()
const score = ref<number>()

const ratings = [1, 2, 3, 4, 5].map(function (value) {
  return { label: value + ' / 5', value }
})

function submit() {
  if (typeof score.value === 'number' && Number.isInteger(score.value) && score.value >= 1 && score.value <= 5)
    emit('submit', score.value)
}
</script>
