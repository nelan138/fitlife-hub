<template>
  <section class="min-w-0 space-y-3">
    <h2 class="text-xl font-semibold text-highlighted">
      {{ title }}
    </h2>

    <p
      v-if="description"
      class="text-sm text-muted"
    >
      {{ description }}
    </p>

    <div
      v-if="!empty"
      class="club-table-wrap"
    >
      <table
        :aria-label="title"
        class="club-table"
      >
        <thead>
          <tr>
            <th
              v-for="column in columns"
              :key="column"
              scope="col"
            >
              {{ column }}
            </th>
          </tr>
        </thead>

        <tbody>
          <slot />
        </tbody>
      </table>
    </div>

    <p
      v-else
      class="rounded-2xl border border-dashed border-default p-5 text-sm text-muted"
    >
      {{ empty }}
    </p>
  </section>
</template>

<script setup lang="ts">
defineProps<{ title: string, columns: string[], description?: string, empty?: string }>()
</script>
