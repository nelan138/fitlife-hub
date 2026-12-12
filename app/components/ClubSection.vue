<template>
  <section>
    <div class="flex min-w-0 flex-wrap items-center justify-between gap-3">
      <div class="min-w-0 space-y-1">
        <h2 class="font-headline text-xl font-semibold wrap-anywhere text-highlighted">
          {{ title }}
        </h2>

        <p
          v-if="description"
          class="max-w-prose text-sm text-muted"
        >
          {{ description }}
        </p>
      </div>

      <slot name="actions" />
    </div>

    <slot />
  </section>
</template>

<script setup lang="ts">
defineProps<{ title: string, description?: string }>()
</script>
