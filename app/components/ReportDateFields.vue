<template>
  <UFormField
    label="From"
    required
  >
    <UInput
      :model-value="from"
      type="date"
      required
      @update:model-value="emit('update:from', String($event))"
    />
  </UFormField>

  <UFormField
    label="Through"
    required
  >
    <UInput
      :model-value="to"
      type="date"
      :min="from"
      required
      @update:model-value="emit('update:to', String($event))"
    />
  </UFormField>
</template>

<script setup lang="ts">
defineProps<{ from: string, to: string }>()
const emit = defineEmits<{ 'update:from': [value: string], 'update:to': [value: string] }>()
</script>
