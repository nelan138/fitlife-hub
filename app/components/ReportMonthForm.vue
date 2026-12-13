<template>
  <form
    class="club-form max-w-xl"
    novalidate
    @submit.prevent="apply"
  >
    <UFormField
      :label="label"
      required
    >
      <UInput
        v-model="selected"
        type="month"
        min="0001-01"
        max="9998-12"
        class="w-full"
      />
    </UFormField>

    <UButton
      type="submit"
      color="neutral"
      :label="action"
      :loading="loading"
    />
  </form>
</template>

<script setup lang="ts">
const props = defineProps<{ month: string, label: string, action: string, loading: boolean }>()
const emit = defineEmits<{ submit: [month: string], invalid: [message: string] }>()
const selected = ref(props.month)

function apply() {
  if (props.loading) return
  if (!reportMonthPattern.test(selected.value)) return emit('invalid', 'Choose a valid month.')

  emit('submit', selected.value)
}
</script>
