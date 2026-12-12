<template>
  <article
    data-print-receipt
    class="club-panel space-y-6"
  >
    <header class="flex flex-wrap items-start justify-between gap-4 border-b border-default pb-5">
      <div class="space-y-1">
        <p class="text-sm font-semibold text-rose-accent">
          {{ receipt.branch }}
        </p>

        <h2 class="font-headline text-2xl font-semibold">
          {{ receipt.kind === 'plan' ? 'Service plan' : 'Retail' }} invoice #{{ receipt.id }}
        </h2>

        <p class="text-sm text-muted">
          {{ receipt.issued }} · Club local time
        </p>
      </div>

      <UButton
        color="neutral"
        variant="outline"
        type="button"
        @click="emit('print')"
      >
        <UIcon
          name="i-lucide-printer"
          class="size-4"
        />

        Print receipt
      </UButton>
    </header>

    <dl class="grid gap-x-5 gap-y-3 text-sm sm:grid-cols-3">
      <div>
        <dt class="text-muted">
          Member
        </dt>

        <dd class="font-semibold">
          {{ receipt.memberName }} · #{{ receipt.memberId }}
        </dd>
      </div>

      <div>
        <dt class="text-muted">
          Issued by
        </dt>

        <dd class="font-semibold">
          {{ receipt.staffName }}
        </dd>
      </div>

      <div>
        <dt class="text-muted">
          Payment method
        </dt>

        <dd class="font-semibold">
          {{ commercePaymentLabel(receipt.payment) }}
        </dd>
      </div>
    </dl>

    <ul class="divide-y divide-default border-y border-default">
      <li
        v-for="line in receipt.lines"
        :key="line.id"
        class="flex flex-wrap justify-between gap-3 py-3"
      >
        <div>
          <strong>{{ line.name }}</strong>

          <p
            v-if="line.starts"
            class="text-sm text-muted"
          >
            {{ line.starts }} to {{ line.expires }}
          </p>

          <p class="text-sm text-muted">
            {{ line.quantity }} × {{ commerceMoney(line.price) }}
          </p>
        </div>

        <span class="ml-auto text-right font-semibold tabular-nums">{{ commerceMoney(line.amount) }}</span>
      </li>
    </ul>

    <dl class="ml-auto grid max-w-sm grid-cols-[1fr_auto] gap-x-5 gap-y-2 text-sm">
      <dt>Subtotal</dt>

      <dd class="text-right tabular-nums">
        {{ commerceMoney(receipt.subtotal) }}
      </dd>

      <dt>Discount</dt>

      <dd class="text-right tabular-nums">
        − {{ commerceMoney(receipt.discount) }}
      </dd>

      <dt class="text-lg font-semibold">
        Paid
      </dt>

      <dd class="text-right tabular-nums text-lg font-semibold">
        {{ commerceMoney(receipt.total) }}
      </dd>

      <dt>Loyalty points earned</dt>

      <dd class="text-right tabular-nums">
        {{ receipt.points }}
      </dd>
    </dl>
  </article>
</template>

<script setup lang="ts">
import type { CommerceReceipt } from '#shared/types/commerce'

defineProps<{ receipt: CommerceReceipt }>()

const emit = defineEmits<{ print: [] }>()
</script>

<style>
@media print {
  body:has([data-print-receipt]) :has([data-print-receipt]) {
    display: block !important;
    position: static !important;
    min-height: 0 !important;
    max-width: none !important;
    margin: 0 !important;
    padding: 0 !important;
  }

  body:has([data-print-receipt]) :has([data-print-receipt]) > :not([data-print-receipt], :has([data-print-receipt])),
  body:has([data-print-receipt]) > :not(:has([data-print-receipt])),
  [data-print-receipt] button {
    display: none !important;
  }

  [data-print-receipt] {
    color: black;
    border: 0;
    background: white;
    box-shadow: none;
  }
}
</style>
