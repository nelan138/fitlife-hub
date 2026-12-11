<template>
  <section class="club-panel flex flex-wrap items-center justify-between gap-4">
    <div class="min-w-0 space-y-1">
      <h2 class="font-headline text-xl font-semibold">
        {{ title }}
      </h2>

      <p class="max-w-prose text-sm text-muted">
        {{ description }}
      </p>
    </div>

    <UButton
      :label="action"
      color="neutral"
      variant="outline"
      :loading="busy"
      :disabled="disabled"
      @click="emit('run')"
    />
  </section>
</template>

<script setup lang="ts">
defineProps<{ title: string, description: string, action: string, busy: boolean, disabled?: boolean }>()
const emit = defineEmits<{ run: [] }>()
</script>
