<template>
  <NuxtLayout
    name="staff"
    title="Branch invoices"
  >
    <div class="space-y-6">
      <section class="club-panel space-y-5">
        <div class="flex flex-wrap items-start justify-between gap-4">
          <div class="space-y-2">
            <h2 class="font-headline text-xl font-semibold">
              Invoice register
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

          <UButton
            :to="kind === 'plan' ? '/checkout/plans' : '/checkout/retail'"
            color="neutral"
          >
            <UIcon
              name="i-lucide-plus"
              class="size-4"
            />

            {{ kind === 'plan' ? 'New plan invoice' : 'New retail invoice' }}
          </UButton>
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

          <UButton
            type="submit"
            color="neutral"
            variant="outline"
          >
            Search
          </UButton>
        </form>

        <UButton
          v-if="error"
          label="Try again"
          variant="outline"
          @click="refresh()"
        />

        <USkeleton
          v-else-if="status === 'pending'"
          class="h-32 rounded-2xl"
        />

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
                  <UButton
                    type="button"
                    color="neutral"
                    variant="outline"
                    :aria-label="'View invoice ' + item.id"
                    @click="openReceipt(item.id)"
                  >
                    View
                  </UButton>
                </td>
              </tr>
            </tbody>
          </table>
        </div>

        <div
          v-if="page > 1 || list?.hasMore"
          class="flex flex-wrap items-center gap-3"
        >
          <UButton
            type="button"
            color="neutral"
            variant="outline"
            :disabled="page <= 1 || status === 'pending'"
            @click="changePage(-1)"
          >
            Previous
          </UButton>

          <span class="text-sm">Page {{ page }}</span>

          <UButton
            type="button"
            color="neutral"
            variant="outline"
            :disabled="!list?.hasMore || status === 'pending'"
            @click="changePage(1)"
          >
            Next
          </UButton>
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

        <UButton
          v-if="receipt"
          type="button"
          color="neutral"
          variant="outline"
          @click="closeReceipt"
        >
          Close receipt
        </UButton>
      </div>
    </div>
  </NuxtLayout>
</template>

<script setup lang="ts">
import type { CommerceKind, CommerceReceipt as Receipt } from '#shared/types/commerce'

definePageMeta({
  middleware: 'authorization',
  roles: ['manager'],
  staffLink: { label: 'Invoices', icon: 'i-lucide-receipt-text' }
})

const filters = usePageFilters()
const toast = useToast()
const kind = computed(() => filters.read('kind') === 'retail' ? 'retail' : 'plan')
const page = computed(() => {
  const value = Number(filters.read('page', '1'))
  return Number.isSafeInteger(value) && value > 0 ? value : 1
})
const query = computed(() => filters.read('q'))
const draftQuery = ref(query.value)
const store = useCommerceStore()
const { user } = useUserSession()
const { data: list, status, error, refresh } = await usePageData('invoice-register-' + user.value?.profileId,
  () => store.invoices(page.value, kind.value, query.value), { watch: [page, kind, query] })
const receipt = ref<Receipt | null>(null)
const receiptStatus = ref('')
const detail = ref<HTMLElement | null>(null)
let request = 0

function closeReceipt() {
  request++
  receipt.value = null
  receiptStatus.value = ''
}

function changePage(delta: number) {
  void filters.update({ page: page.value + delta })
  closeReceipt()
}

function selectKind(value: CommerceKind) {
  if (kind.value === value) return
  void filters.update({ kind: value, page: undefined })
  closeReceipt()
}

function applySearch() {
  void filters.update({ q: draftQuery.value.trim() || undefined, page: undefined })
  closeReceipt()
}

async function openReceipt(id: number) {
  const current = ++request
  receipt.value = null
  receiptStatus.value = 'Loading receipt…'
  requestAnimationFrame(() => detail.value?.focus())
  try {
    const result = await store.receipt(id)
    if (request !== current) return
    receipt.value = result
    receiptStatus.value = ''
  } catch (err) {
    if (request !== current) return
    receiptStatus.value = ''
    toast.add({ title: commerceFailure(err), color: 'error' })
  }
}
</script>
