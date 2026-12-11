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
      @update:model-value="emit('update:modelValue', Number($event))"
    />
  </UFormField>
</template>

<script setup lang="ts">
defineProps<{ modelValue?: number }>()
const emit = defineEmits<{ 'update:modelValue': [value: number] }>()
</script>
