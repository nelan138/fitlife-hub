<template>
  <div class="space-y-6">
    <template v-if="receipt">
      <p
        class="flex items-center gap-2 font-semibold text-success"
        role="status"
      >
        <UIcon
          name="i-lucide-circle-check"
          class="size-5"
        />

        Payment recorded
      </p>

      <CommerceReceipt :receipt="receipt" />

      <UButton
        type="button"
        color="neutral"
        variant="outline"
        @click="newInvoice"
      >
        Start another invoice
      </UButton>
    </template>

    <section
      v-else-if="createdId"
      class="club-panel space-y-4"
    >
      <p>Payment recorded on invoice #{{ createdId }}.</p>

      <UButton
        type="button"
        color="neutral"
        variant="outline"
        :disabled="busy"
        @click="loadReceipt"
      >
        View receipt
      </UButton>
    </section>

    <div v-else>
      <label class="club-field">
        Branch
        <select
          v-model="selectedBranch"
          :disabled="busy"
          @change="cart = []"
        >
          <option
            v-for="option in context?.branches"
            :key="option.id"
            :value="option.id"
          >
            {{ option.name }}
          </option>
        </select>
      </label>

      <UButton
        v-if="branchError"
        label="Reload branches"
        variant="outline"
        @click="reloadBranches()"
      />

      <p v-else-if="!branch">
        No current branch assignment.
      </p>
    </div>

    <div
      v-if="branch && !createdId && !receipt"
      class="grid items-start gap-6 xl:grid-cols-[minmax(0,1fr)_minmax(22rem,0.85fr)]"
    >
      <div class="min-w-0 space-y-6">
        <section
          v-if="!receipt"
          class="club-panel space-y-4"
        >
          <h2 class="font-headline text-xl font-semibold">
            Member
          </h2>

          <MemberLookupForm
            v-if="user?.role === 'sales'"
            id-only
            @search="selectMember(Number($event.memberId))"
            @change="selectMember(null)"
            @invalid="toast.add({ title: $event, color: 'error' })"
          />

          <ClubMemberPicker
            v-else
            @select="selectMember"
          />
        </section>

        <section
          class="club-panel space-y-4"
          aria-label="Local catalog"
        >
          <div class="flex flex-wrap items-start justify-between gap-3">
            <div>
              <h2 class="font-headline text-xl font-semibold">
                {{ isPlan ? 'Service plans' : 'Products' }}
              </h2>

              <p
                v-if="catalog"
                class="text-sm text-muted"
              >
                {{ catalog.branch.name }}
              </p>
            </div>

            <UButton
              color="neutral"
              variant="outline"
              type="button"
              :disabled="loading"
              @click="refresh()"
            >
              <UIcon
                name="i-lucide-refresh-cw"
                class="size-4"
              />

              Refresh
            </UButton>
          </div>

          <label class="club-field">
            {{ isPlan ? 'Find a plan' : 'Find a product' }}
            <input
              v-model="query"
              type="search"
              placeholder="Name, category or ID"
            >
          </label>

          <UButton
            v-if="catalogError"
            label="Reload catalog"
            variant="outline"
            @click="refresh()"
          />

          <p
            v-else-if="loading"
            role="status"
          >
            Loading branch catalog…
          </p>

          <ul
            v-else-if="matches.length"
            class="max-h-96 divide-y divide-default overflow-y-auto lg:max-h-[36rem]"
          >
            <li
              v-for="item in matches"
              :key="item.id"
              class="flex flex-wrap items-center justify-between gap-3 py-3"
            >
              <div class="min-w-0 space-y-1">
                <strong class="wrap-anywhere">{{ item.name }}</strong>

                <p
                  v-if="itemDetails(item)"
                  class="text-sm text-muted"
                >
                  {{ itemDetails(item) }}
                </p>

                <p
                  v-if="item.renewFrom"
                  class="text-sm text-primary"
                >
                  Renew from {{ item.renewFrom }}
                </p>

                <p class="text-sm font-semibold">
                  {{ commerceMoney(item.price) }}
                </p>
              </div>

              <UButton
                color="neutral"
                variant="outline"
                type="button"
                :aria-label="(item.renewFrom ? 'Renew ' : 'Add ') + item.name"
                :disabled="inCart(item.id) || (!isPlan && !item.stock) || (isPlan && memberId === null)"
                @click="add(item)"
              >
                {{ inCart(item.id) ? 'Added' : item.renewFrom ? 'Renew' : 'Add' }}
              </UButton>
            </li>
          </ul>

          <p
            v-else
            class="text-sm text-muted"
            role="status"
          >
            No matching {{ isPlan ? 'plans' : 'products' }}.
          </p>

          <p
            v-if="isPlan && !memberId"
            class="text-sm text-muted"
          >
            Choose the member to see renewal dates and add plans.
          </p>

          <a
            v-if="cart.length"
            href="#checkout-invoice"
            class="text-sm font-semibold text-primary underline xl:hidden"
          >
            Review invoice ({{ cart.length }})
          </a>
        </section>
      </div>

      <CommerceInvoiceForm
        :is-plan="isPlan"
        :member-id="memberId"
        :branch-id="branch.id"
        :today="catalog?.branch.today"
        :cart="lines"
        :busy="busy"
        :ready="status === 'success' && catalog?.branch.id === branch.id"
        @edit="edit"
        @remove="remove"
        @invalid="toast.add({ title: $event, color: 'error' })"
        @submit="confirmPayment"
      />
    </div>
  </div>
</template>

<script setup lang="ts">
import type { CommerceItem, CommerceKind, CommerceReceipt } from '#shared/types/commerce'

import type { CartLine } from './CommerceInvoiceForm.vue'
import type { InvoiceRequest } from '#shared/types/club'

const props = defineProps<{ kind: CommerceKind }>()
const { user } = useUserSession()
const isPlan = computed(() => props.kind === 'plan')
const memberId = ref<number | null>(null)
const toast = useToast()
const store = useCommerceStore()
const training = useTrainingStore()
const actorKey = user.value?.role + '-' + user.value?.profileId
const { data: context, error: branchError, refresh: reloadBranches } = await usePageData('counter-branches-' + actorKey, training.branches)
const selectedBranch = ref(context.value?.branches[0]?.id)
const branch = computed(() => context.value?.branches.find(item => item.id === selectedBranch.value) ?? context.value?.branches[0])
const { data: catalog, status, error: catalogError, refresh } = await usePageData(
  'checkout-' + actorKey + '-' + props.kind, async () => {
    if (!branch.value || !context.value) return { branch: { id: 0, name: '', today: '' }, items: [] }
    const items = isPlan.value ? await store.plans(branch.value.id, memberId.value ?? undefined) : await store.products(branch.value.id)
    return { branch: { ...branch.value, today: context.value.today }, items }
  }, { watch: [branch, memberId] }
)

const query = ref('')
const cart = ref<CartLine[]>([])
const receipt = ref<CommerceReceipt | null>(null)
const busy = ref(false)
const createdId = ref<number | null>(null)

const matches = computed(() => filterCommerceItems(catalog.value?.items ?? [], query.value))
const available = computed(() => new Map(catalog.value?.items.map(item => [item.id, item]) ?? []))
const loading = computed(() => status.value === 'pending')
const lines = computed(() => cart.value.map((line) => {
  const item = available.value.get(line.item.id)
  return { ...line, available: Boolean(item), stock: item?.stock ?? 0, price: item?.price ?? line.item.price }
}))

function selectMember(id: number | null) {
  if (memberId.value !== id && isPlan.value) cart.value = []
  memberId.value = id
}

function inCart(id: number) {
  return cart.value.some(line => line.item.id === id)
}

function itemDetails(item: CommerceItem) {
  if (!isPlan.value) return item.category + ' · ' + item.stock + ' in stock'
  const duration = item.category + ' · ' + item.months + ' months'
  return [item.name === duration ? '' : duration, item.sessions ? item.sessions + ' PT sessions' : ''].filter(Boolean).join(' · ')
}

function add(item: CommerceItem) {
  if (!catalog.value || inCart(item.id)) return
  cart.value.push({ item, quantity: 1, starts: item.renewFrom ?? catalog.value.branch.today })
}

function remove(id: number) {
  cart.value = cart.value.filter(line => line.item.id !== id)
}

function edit(line: CartLine) {
  cart.value = cart.value.map(item => item.item.id === line.item.id ? line : item)
}

async function confirmPayment(input: InvoiceRequest) {
  if (busy.value || status.value !== 'success' || input.memberId !== memberId.value) return
  if (branch.value?.id !== input.branchId || catalog.value?.branch.id !== input.branchId) return

  busy.value = true
  try {
    const result = await store.create(input)
    createdId.value = result.MaHD
    await loadReceipt()
  } catch (error) {
    if (!commerceRejected(error)) cart.value = []
    toast.add({ title: commerceRejected(error) ? commerceFailure(error) : 'Payment status unknown. Check the invoice register before starting another sale.', color: 'error' })
    await refresh()
  } finally {
    busy.value = false
  }
}

async function loadReceipt() {
  if (!createdId.value) return
  try {
    receipt.value = await store.receipt(createdId.value)
  } catch (error) {
    toast.add({ title: commerceFailure(error), color: 'error' })
  }
}

async function newInvoice() {
  createdId.value = null
  selectMember(null)
  cart.value = []
  query.value = ''
  receipt.value = null
  await refresh()
}
</script>
