<template>
  <section>
    <div class="min-w-0 space-y-1">
      <h2 class="font-headline text-xl font-semibold text-highlighted">
        {{ title }}
      </h2>

      <p
        v-if="description"
        class="max-w-prose text-sm text-muted"
      >
        {{ description }}
      </p>
    </div>

    <slot />
  </section>
</template>

<script setup lang="ts">
defineProps<{ title: string, description?: string }>()
</script>
