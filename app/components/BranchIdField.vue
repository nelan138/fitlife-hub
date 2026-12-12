<template>
  <UFormField
    label="Branch ID"
    required
  >
    <UInput
      type="number"
      :model-value="modelValue"
      :min="1"
      :max="2147483647"
      required
      class="w-full"
      @update:model-value="emit('update:modelValue', typeof $event === 'number' ? $event : undefined)"
    />
  </UFormField>
</template>

<script setup lang="ts">
defineProps<{ modelValue?: number }>()
const emit = defineEmits<{ 'update:modelValue': [value: number | undefined] }>()
</script>
