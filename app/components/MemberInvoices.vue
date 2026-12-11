<template>
  <section
    class="space-y-5"
    aria-label="My invoices"
  >
    <div
      v-if="receipt"
      class="space-y-4"
    >
      <UButton
        type="button"
        color="neutral"
        variant="outline"
        @click="receipt = null"
      >
        Back to my invoices
      </UButton>

      <CommerceReceipt :receipt="receipt" />
    </div>

    <template v-else>
      <UButton
        v-if="error"
        label="Try again"
        variant="outline"
        @click="refresh()"
      />

      <USkeleton
        v-else-if="pending"
        class="h-32 rounded-2xl"
      />

      <p
        v-else-if="!data?.items?.length"
        class="text-muted"
      >
        No invoices yet.
      </p>

      <ul
        v-else
        class="divide-y divide-default border-y border-default"
      >
        <li
          v-for="row in data?.items ?? []"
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
        v-if="page > 1 || data?.hasMore"
        class="flex items-center gap-3"
      >
        <UButton
          color="neutral"
          variant="outline"
          type="button"
          :disabled="page === 1"
          @click="page--"
        >
          Previous
        </UButton>

        <span>Page {{ page }}</span>

        <UButton
          color="neutral"
          variant="outline"
          type="button"
          :disabled="!data?.hasMore"
          @click="page++"
        >
          Next
        </UButton>
      </div>
    </template>
  </section>
</template>

<script setup lang="ts">
import type { CommerceReceipt } from '#shared/types/commerce'
import { commerceFailure, commerceMoney } from '~/utils/commerce'

const toast = useToast()
const page = ref(1)
const receipt = ref<CommerceReceipt | null>(null)
const message = ref('')
const store = useCommerceStore()
const { user } = useUserSession()
const { data, pending, error, refresh } = await usePageData('member-invoices-' + user.value?.profileId,
  () => store.invoices(page.value), { watch: [page] })
let request = 0

async function open(id: number) {
  const current = ++request
  message.value = 'Loading invoice…'
  try {
    const result = await store.receipt(id)
    if (current === request) {
      message.value = ''
      receipt.value = result
    }
  } catch (error) {
    if (current !== request) return
    message.value = ''
    toast.add({ title: commerceFailure(error), color: 'error' })
  }
}
</script>
