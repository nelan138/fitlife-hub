<template>
  <form
    class="club-form max-w-3xl lg:grid-cols-[1fr_1fr_auto]"
    @submit.prevent="emit('apply', { date, period })"
  >
    <label class="club-field">
      <span>Reporting period</span>

      <select v-model="period">
        <option value="day">Day</option>

        <option value="month">Month</option>

        <option value="quarter">Quarter</option>

        <option value="year">Year</option>
      </select>
    </label>

    <label class="club-field">
      <span>Date in period</span>

      <input
        v-model="date"
        type="date"
        min="0001-01-01"
        max="9998-12-31"
        required
      >
    </label>

    <button
      type="submit"
      class="club-button"
    >
      View report
    </button>
  </form>
</template>

<script setup lang="ts">
import type { ReportFilter } from '#shared/types/reporting'

const props = defineProps<{ filter: ReportFilter }>()
const emit = defineEmits<{ apply: [value: ReportFilter] }>()
const period = ref(props.filter.period)
const date = ref(props.filter.date)
</script>
