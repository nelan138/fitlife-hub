<template>
  <section class="grid gap-5 rounded-3xl bg-blush p-5 text-ink sm:p-7 lg:grid-cols-2 lg:items-center">
    <div class="space-y-2">
      <p class="text-sm font-semibold text-rose-accent">
        {{ scope }}
      </p>

      <h2 class="text-lg font-semibold">
        Net revenue
      </h2>

      <p class="font-headline text-3xl font-semibold tracking-tight sm:text-4xl">
        {{ reportingMoney(totals.revenue) }}
      </p>

      <p class="text-sm">
        {{ reportingRange(starts, ends) }}
      </p>
    </div>

    <dl class="grid gap-3 rounded-2xl bg-white/75 p-4 sm:grid-cols-3">
      <div
        v-for="entry in details"
        :key="entry.label"
      >
        <dt class="text-sm">
          {{ entry.label }}
        </dt>

        <dd class="mt-1 font-semibold tabular-nums">
          {{ entry.value }}
        </dd>
      </div>
    </dl>
  </section>
</template>

<script setup lang="ts">
import type { RevenueTotals } from '#shared/types/reporting'

const props = defineProps<{ scope: string, totals: RevenueTotals, starts: string, ends: string }>()

const details = computed(() => [
  { label: 'Plan revenue', value: reportingMoney(props.totals.planRevenue) },
  { label: 'Retail revenue', value: reportingMoney(props.totals.retailRevenue) },
  { label: 'Paid invoices', value: props.totals.invoices }
])
</script>
