<template>
  <ClubSection
    :title="title"
    :description="description"
    class="club-panel flex flex-wrap items-center justify-between gap-4"
  >
    <UButton
      :label="action"
      color="neutral"
      variant="outline"
      :loading="busy"
      :disabled="disabled"
      @click="emit('run')"
    />
  </ClubSection>
</template>

<script setup lang="ts">
defineProps<{ title: string, description: string, action: string, busy: boolean, disabled?: boolean }>()
const emit = defineEmits<{ run: [] }>()
</script>
