<template>
  <ClubSection
    :title="title"
    :description="description"
    class="min-w-0 space-y-3"
  >
    <div
      v-if="!empty"
      class="club-table-wrap"
    >
      <table class="club-table">
        <caption class="sr-only">
          {{ title }}
        </caption>

        <thead>
          <tr>
            <th
              v-for="column in columns"
              :key="column"
              scope="col"
              :class="{ numeric: numericColumns?.includes(column) }"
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

    <UEmpty
      v-else
      :title="empty"
      size="sm"
      class="rounded-2xl"
    >
      <template
        v-if="$slots['empty-action']"
        #actions
      >
        <slot name="empty-action" />
      </template>
    </UEmpty>
  </ClubSection>
</template>

<script setup lang="ts">
defineProps<{ title: string, columns: string[], numericColumns?: string[], description?: string, empty?: string }>()
</script>
