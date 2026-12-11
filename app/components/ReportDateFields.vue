<template>
  <UFormField
    label="From"
    required
  >
    <UInput
      v-model="from"
      type="date"
      required
    />
  </UFormField>

  <UFormField
    label="Through"
    required
  >
    <UInput
      v-model="to"
      type="date"
      :min="from"
      required
    />
  </UFormField>
</template>

<script setup lang="ts">
const from = defineModel<string>('from', { required: true })
const to = defineModel<string>('to', { required: true })
</script>
