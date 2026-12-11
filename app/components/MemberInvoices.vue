<template>
  <section
    class="space-y-5"
    aria-label="My invoices"
  >
    <div
      v-if="receipt"
      class="space-y-4"
    >
      <button
        type="button"
        class="club-secondary"
        @click="receipt = null"
      >
        Back to my invoices
      </button>

      <CommerceReceipt :receipt="receipt" />
    </div>

    <template v-else>
      <p
        v-if="error"
        role="alert"
      >
        Couldn’t load invoices. <button
          class="club-secondary"
          @click="refresh()"
        >
          Try again
        </button>
      </p>

      <p
        v-else-if="!data?.rows?.length"
        class="text-muted"
      >
        No invoices yet.
      </p>

      <ul
        v-else
        class="divide-y divide-default border-y border-default"
      >
        <li
          v-for="row in data?.rows ?? []"
          :key="row.id"
        >
          <button
            class="flex w-full flex-wrap items-center justify-between gap-4 px-2 py-4 text-left hover:bg-blush"
            type="button"
            @click="open(row.id)"
          >
            <div>
              <strong>{{ row.kind === 'plan' ? 'Service plan' : 'Retail' }} invoice #{{ row.id }}</strong>

              <p class="text-sm text-muted">
                {{ row.branch }} · {{ row.issued }}
              </p>
            </div>

            <span class="font-semibold">{{ commerceMoney(row.total) }}</span>
          </button>
        </li>
      </ul>

      <p
        v-if="message"
        role="status"
      >
        {{ message }}
      </p>

      <div
        v-if="page > 1 || data?.more"
        class="flex items-center gap-3"
      >
        <button
          class="club-secondary"
          type="button"
          :disabled="page === 1"
          @click="page--"
        >
          Previous
        </button>

        <span>Page {{ page }}</span>

        <button
          class="club-secondary"
          type="button"
          :disabled="!data?.more"
          @click="page++"
        >
          Next
        </button>
      </div>
    </template>
  </section>
</template>

<script setup lang="ts">
import type { CommerceReceipt } from '#shared/types/commerce'
import { commerceFailure, commerceMoney } from '~/utils/commerce'

const page = ref(1)
const receipt = ref<CommerceReceipt | null>(null)
const message = ref('')
interface InvoicePage {
  rows: { id: number, issued: string, branch: string, kind: string, total: number }[]
  more: boolean
}
const { data, error, refresh } = await useFetch<InvoicePage>('/api/catalog/invoices', { query: { page } })
let request = 0

async function open(id: number) {
  const current = ++request
  message.value = 'Loading invoice…'
  try {
    const result = await $fetch<CommerceReceipt>('/api/commerce/invoices/' + id)
    if (current === request) {
      message.value = ''
      receipt.value = result
    }
  } catch (error) {
    if (current === request) message.value = commerceFailure(error)
  }
}
</script>
