<template>
  <UAlert
    role="alert"
    color="error"
    variant="subtle"
    :title="reportingFailure(error)"
    :actions="[{ label: 'Try again', onClick: () => emit('retry') }]"
  />
</template>

<script setup lang="ts">
defineProps<{ error: unknown }>()
const emit = defineEmits<{ retry: [] }>()
</script>
