<template>
  <StaffPortal title="Branch invoices">
    <div class="space-y-6">
      <section class="club-panel space-y-5">
        <div class="flex flex-wrap items-start justify-between gap-4">
          <div class="space-y-2">
            <h2 class="font-headline text-xl font-semibold">
              {{ list?.branch ?? 'Invoice register' }}
            </h2>

            <div
              class="portal-switch"
              role="group"
              aria-label="Invoice type"
            >
              <button
                type="button"
                :aria-pressed="kind === 'plan'"
                @click="selectKind('plan')"
              >
                Service plans
              </button>

              <button
                type="button"
                :aria-pressed="kind === 'retail'"
                @click="selectKind('retail')"
              >
                Retail
              </button>
            </div>
          </div>

          <NuxtLink
            :to="kind === 'plan' ? '/checkout/plans' : '/checkout/retail'"
            class="club-button"
          >
            <UIcon
              name="i-lucide-plus"
              class="size-4"
            />

            {{ kind === 'plan' ? 'New plan invoice' : 'New retail invoice' }}
          </NuxtLink>
        </div>

        <form
          class="flex flex-wrap items-end gap-3"
          @submit.prevent="applySearch"
        >
          <label class="club-field max-w-lg min-w-0 flex-1">
            Find an invoice
            <input
              v-model="draftQuery"
              type="search"
              maxlength="100"
              placeholder="Invoice ID, member or employee"
            >
          </label>

          <button
            type="submit"
            class="club-secondary"
          >
            Search
          </button>
        </form>

        <p
          v-if="error"
          class="text-error"
          role="alert"
        >
          {{ commerceFailure(error) }}
        </p>

        <p
          v-else-if="status === 'pending'"
          role="status"
        >
          Loading invoices…
        </p>

        <p
          v-else-if="!list?.items.length"
          role="status"
          class="text-muted"
        >
          No matching {{ kind === 'plan' ? 'service plan' : 'retail' }} invoices.
        </p>

        <div
          v-else
          class="club-table-wrap"
        >
          <table class="club-table">
            <caption class="sr-only">
              {{ kind === 'plan' ? 'Service plan' : 'Retail' }} invoices
            </caption>

            <thead>
              <tr>
                <th scope="col">
                  Invoice
                </th>

                <th scope="col">
                  Member
                </th>

                <th scope="col">
                  Employee
                </th>

                <th scope="col">
                  Payment
                </th>

                <th scope="col">
                  Paid
                </th>

                <th scope="col">
                  <span class="sr-only">Actions</span>
                </th>
              </tr>
            </thead>

            <tbody>
              <tr
                v-for="item in list.items"
                :key="item.id"
              >
                <td>
                  <strong>#{{ item.id }}</strong>

                  <p class="text-xs text-muted">
                    {{ item.issued }}
                  </p>
                </td>

                <td>{{ item.memberName }}</td>

                <td>{{ item.staffName }}</td>

                <td>{{ commercePaymentLabel(item.payment) }}</td>

                <td>{{ commerceMoney(item.total) }}</td>

                <td>
                  <button
                    type="button"
                    class="club-secondary"
                    :aria-label="'View invoice ' + item.id"
                    @click="openReceipt(item.id)"
                  >
                    View
                  </button>
                </td>
              </tr>
            </tbody>
          </table>
        </div>

        <div
          v-if="page > 1 || list?.hasMore"
          class="flex flex-wrap items-center gap-3"
        >
          <button
            type="button"
            class="club-secondary"
            :disabled="page <= 1 || status === 'pending'"
            @click="changePage(-1)"
          >
            Previous
          </button>

          <span class="text-sm">Page {{ page }}</span>

          <button
            type="button"
            class="club-secondary"
            :disabled="!list?.hasMore || status === 'pending'"
            @click="changePage(1)"
          >
            Next
          </button>
        </div>
      </section>

      <div
        v-if="receiptStatus || receipt"
        ref="detail"
        class="space-y-3 scroll-mt-4"
        tabindex="-1"
      >
        <p
          v-if="receiptStatus"
          role="status"
        >
          {{ receiptStatus }}
        </p>

        <CommerceReceipt
          v-if="receipt"
          :receipt="receipt"
        />

        <button
          v-if="receipt"
          type="button"
          class="club-secondary"
          @click="closeReceipt"
        >
          Close receipt
        </button>
      </div>
    </div>
  </StaffPortal>
</template>

<script setup lang="ts">
import type { CommerceKind, CommerceInvoiceSummary, CommerceReceipt as Receipt } from '#shared/types/commerce'

definePageMeta({
  middleware: 'authorization',
  roles: ['manager'],
  staffLink: { label: 'Invoices', icon: 'i-lucide-receipt-text' }
})

const kind = ref<CommerceKind>('plan')
const page = ref(1)
const draftQuery = ref('')
const query = ref('')
const { data: list, status, error } = await useFetch<{ branch: string, items: CommerceInvoiceSummary[], hasMore: boolean }>('/api/commerce/invoices', {
  query: computed(() => ({ kind: kind.value, page: page.value, q: query.value }))
})
const receipt = ref<Receipt | null>(null)
const receiptStatus = ref('')
const detail = useTemplateRef('detail')
let request = 0

function closeReceipt() {
  request++
  receipt.value = null
  receiptStatus.value = ''
}

function changePage(delta: number) {
  page.value += delta
  closeReceipt()
}

function selectKind(value: CommerceKind) {
  if (kind.value === value) return
  kind.value = value
  page.value = 1
  closeReceipt()
}

function applySearch() {
  query.value = draftQuery.value.trim()
  page.value = 1
  closeReceipt()
}

async function openReceipt(id: number) {
  const current = ++request
  receipt.value = null
  receiptStatus.value = 'Loading receipt…'
  await nextTick()
  detail.value?.focus()
  try {
    const result = await $fetch<Receipt>('/api/commerce/invoices/' + id)
    if (request !== current) return
    receipt.value = result
    receiptStatus.value = ''
  } catch (err) {
    if (request === current) receiptStatus.value = commerceFailure(err)
  }
}
</script>
