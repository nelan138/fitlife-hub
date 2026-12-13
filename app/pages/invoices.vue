<template>
  <NuxtLayout
    name="staff"
    title="Branch invoices"
  >
    <div class="space-y-6">
      <ClubSection
        title="Invoice register"
        class="club-panel space-y-5"
      >
        <template #actions>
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
        </template>

        <form
          class="flex flex-col gap-4 sm:flex-row sm:items-end"
          @submit.prevent="applySearch"
        >
          <UFormField label="Invoice type">
            <USelect
              :model-value="kind"
              :items="kinds"
              class="w-full"
              @update:model-value="selectKind"
            />
          </UFormField>

          <UFormField
            label="Find an invoice"
            class="min-w-0 flex-1"
          >
            <UInput
              v-model="draftQuery"
              type="search"
              maxlength="100"
              placeholder="Invoice ID, member or employee"
              class="w-full"
            />
          </UFormField>

          <UButton
            type="submit"
            :loading="status === 'pending'"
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

        <div
          v-else-if="!list?.items.length"
          class="space-y-3"
        >
          <p
            role="status"
            class="text-muted"
          >
            No matching {{ kind === 'plan' ? 'service plan' : 'retail' }} invoices.
          </p>

          <UButton
            v-if="query"
            label="Clear search"
            variant="outline"
            color="neutral"
            @click="draftQuery = ''; applySearch()"
          />
        </div>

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

                <th
                  scope="col"
                  class="numeric"
                >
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

                <td class="numeric">
                  {{ commerceMoney(item.total) }}
                </td>

                <td>
                  <UButton
                    type="button"
                    color="neutral"
                    variant="outline"
                    :loading="opening === item.id"
                    @click="openReceipt(item.id)"
                  >
                    View <span class="sr-only">invoice {{ item.id }}</span>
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
      </ClubSection>

      <div
        v-if="opening !== null || receipt"
        ref="detail"
        class="space-y-3 scroll-mt-4"
        tabindex="-1"
      >
        <USkeleton
          v-if="opening !== null"
          class="h-64 rounded-3xl"
        />

        <CommerceReceipt
          v-else-if="receipt"
          :receipt="receipt"
          @print="printCommerceReceipt"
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
definePageMeta({
  middleware: 'authorization',
  roles: ['manager'],
  staffLink: { label: 'Invoices', icon: 'i-lucide-receipt-text' }
})

const filters = usePageFilters()
const toast = useToast()

const kinds: { label: string, value: CommerceKind }[] = [
  { label: 'Service plans', value: 'plan' },
  { label: 'Retail', value: 'retail' }
]

const kind = computed(function () {
  return filters.read('kind') === 'retail' ? 'retail' : 'plan'
})

const page = computed(function () {
  const value = Number(filters.read('page', '1'))
  return Number.isSafeInteger(value) && value > 0 ? value : 1
})

const query = computed(function () {
  return filters.read('q')
})

const draftQuery = ref(query.value)
const store = useCommerceStore()
const { user } = useUserSession()

const { data: list, status, error, refresh } = await usePageData('invoice-register-' + user.value?.profileId,
  function () {
    return store.invoices(page.value, kind.value, query.value)
  }, { watch: [page, kind, query] })

const receipt = ref<CommerceReceipt | null>(null)
const opening = ref<number | null>(null)
const detail = ref<HTMLElement | null>(null)
let request = 0

function closeReceipt() {
  request++
  receipt.value = null
  opening.value = null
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
  opening.value = id
  requestAnimationFrame(function () {
    return detail.value?.focus()
  })
  try {
    const result = await store.receipt(id)
    if (request !== current) return
    receipt.value = result
    opening.value = null
  } catch (err) {
    if (request !== current) return
    opening.value = null
    toast.add({ title: commerceFailure(err), color: 'error' })
  }
}
</script>
