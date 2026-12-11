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

      <button
        type="button"
        class="club-secondary"
        @click="newInvoice"
      >
        Start another invoice
      </button>
    </template>

    <section
      v-else-if="pendingPayment"
      class="club-panel max-w-2xl space-y-4"
      aria-live="polite"
    >
      <h2 class="font-headline text-xl font-semibold">
        {{ busy ? 'Recording payment…' : 'Confirm payment status' }}
      </h2>

      <p>Member #{{ pendingPayment.memberId }} · {{ commerceMoney(pendingTotal) }}</p>

      <p
        v-if="failure"
        role="alert"
      >
        {{ failure }}
      </p>

      <button
        type="button"
        class="club-button"
        :disabled="busy"
        @click="recordPayment"
      >
        {{ busy ? 'Please wait…' : 'Check this payment' }}
      </button>
    </section>

    <div
      v-show="!receipt && !pendingPayment"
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

            <button
              class="club-secondary"
              type="button"
              :disabled="loading"
              @click="refresh()"
            >
              <UIcon
                name="i-lucide-refresh-cw"
                class="size-4"
              />

              Refresh
            </button>
          </div>

          <label class="club-field">
            {{ isPlan ? 'Find a plan' : 'Find a product' }}
            <input
              v-model="query"
              type="search"
              placeholder="Name, category or ID"
            >
          </label>

          <p
            v-if="catalogError"
            class="text-error"
            role="alert"
          >
            {{ commerceFailure(catalogError) }}
          </p>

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

              <button
                class="club-secondary"
                type="button"
                :aria-label="(item.renewFrom ? 'Renew ' : 'Add ') + item.name"
                :disabled="inCart(item.id) || (!isPlan && !item.stock) || (isPlan && memberId === null)"
                @click="add(item)"
              >
                {{ inCart(item.id) ? 'Added' : item.renewFrom ? 'Renew' : 'Add' }}
              </button>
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

      <form
        id="checkout-invoice"
        class="club-panel min-w-0 space-y-5"
        @submit.prevent="confirmPayment"
      >
        <h2 class="font-headline text-xl font-semibold">
          Invoice
        </h2>

        <p
          v-if="memberId"
          class="text-sm text-muted"
        >
          Member #{{ memberId }}
        </p>

        <p
          v-if="!cart.length"
          class="text-sm text-muted"
        >
          Add {{ isPlan ? 'a plan' : 'a product' }} to start this invoice.
        </p>

        <ul
          v-else
          class="divide-y divide-default border-y border-default"
        >
          <li
            v-for="line in cart"
            :key="line.item.id"
            class="space-y-3 py-3"
          >
            <div class="flex items-start justify-between gap-3">
              <div class="min-w-0">
                <strong class="wrap-anywhere">{{ line.item.name }}</strong>

                <p class="text-sm text-muted">
                  {{ commerceMoney(priceFor(line)) }} each
                </p>
              </div>

              <button
                type="button"
                class="text-sm font-semibold text-rose-accent underline"
                :aria-label="'Remove ' + line.item.name"
                @click="remove(line.item.id)"
              >
                Remove
              </button>
            </div>

            <label
              v-if="isPlan"
              class="club-field"
            >
              Start date
              <input
                v-model="line.starts"
                type="date"
                :min="catalog?.branch.today"
                required
              >
            </label>

            <label
              v-else
              class="club-field"
            >
              Quantity
              <input
                v-model.number="line.quantity"
                type="number"
                inputmode="numeric"
                min="1"
                :max="Math.min(stockFor(line), 32767)"
                step="1"
                required
              >
            </label>

            <div class="flex flex-wrap justify-between gap-3 text-sm">
              <span class="text-muted">Line total</span>

              <strong>{{ commerceMoney(priceFor(line) * Number(line.quantity)) }}</strong>
            </div>

            <p
              v-if="!available.has(line.item.id) || (!isPlan && stockFor(line) < Number(line.quantity))"
              class="text-sm text-error"
            >
              The branch cannot supply this item in the requested quantity.
            </p>
          </li>
        </ul>

        <label class="club-field">
          Discount (VND)
          <input
            v-model.number="discount"
            type="number"
            inputmode="numeric"
            min="0"
            :max="subtotal"
            step="1"
            required
          >
        </label>

        <label class="club-field">
          Payment method
          <select v-model="payment">
            <option value="cash">Cash</option>

            <option value="card">Card</option>

            <option value="vnpay">VNPay</option>
          </select>
        </label>

        <p class="text-sm text-muted">
          Confirm after collecting payment at the counter.
        </p>

        <dl class="grid grid-cols-[1fr_auto] gap-x-4 gap-y-2 rounded-2xl bg-blush p-4 text-sm text-ink">
          <dt>Subtotal</dt>

          <dd class="text-right">
            {{ commerceMoney(subtotal) }}
          </dd>

          <dt class="text-lg font-semibold">
            Amount due
          </dt>

          <dd class="text-right text-lg font-semibold">
            {{ commerceMoney(total) }}
          </dd>

          <dt>Loyalty points</dt>

          <dd class="text-right">
            {{ Math.floor(total / 100000) }}
          </dd>
        </dl>

        <p
          v-if="failure"
          class="text-sm text-error"
          role="alert"
        >
          {{ failure }}
        </p>

        <button
          class="club-button"
          type="submit"
          :disabled="!canPay || busy"
        >
          <UIcon
            name="i-lucide-receipt"
            class="size-4"
          />

          Confirm payment
        </button>
      </form>
    </div>
  </div>
</template>

<script setup lang="ts">
import type { CommerceCatalog, CommerceCheckoutRequest, CommerceItem, CommerceKind, CommerceReceipt, PaymentMethod } from '#shared/types/commerce'

interface CartLine { item: CommerceItem, quantity: number | string, starts: string }

const props = defineProps<{ kind: CommerceKind }>()
const { user } = useUserSession()
const isPlan = computed(() => props.kind === 'plan')
const memberId = ref<number | null>(null)
const toast = useToast()
const catalogQuery = computed(() => ({ kind: props.kind, memberId: isPlan.value ? memberId.value ?? undefined : undefined }))
const { data: catalog, status, error: catalogError, refresh } = await useFetch<CommerceCatalog>('/api/commerce/catalog', {
  key: 'checkout-catalog-' + props.kind,
  query: catalogQuery
})

const query = ref('')
const cart = ref<CartLine[]>([])
const discount = ref<number | string>(0)
const payment = ref<PaymentMethod>('cash')
const receipt = ref<CommerceReceipt | null>(null)
const failure = ref('')
const busy = ref(false)
const { pending: pendingPayment, remember } = usePendingCommerceRequest<CommerceCheckoutRequest>('checkout:' + user.value?.profileId + ':' + props.kind)

const matches = computed(() => filterCommerceItems(catalog.value?.items ?? [], query.value))
const available = computed(() => new Map(catalog.value?.items.map(item => [item.id, item]) ?? []))
const loading = computed(() => status.value === 'pending')
const subtotal = computed(() => cart.value.reduce((sum, line) => sum + priceFor(line) * Number(line.quantity), 0))
const total = computed(() => Math.max(0, subtotal.value - Number(discount.value)))
const canPay = computed(() => {
  const today = catalog.value?.branch.today
  if (!memberId.value || !cart.value.length || !today || catalogError.value || loading.value) return false
  if (typeof discount.value !== 'number' || !Number.isSafeInteger(discount.value) || discount.value < 0 || discount.value > subtotal.value) return false
  return cart.value.every(line => available.value.has(line.item.id) && (isPlan.value
    ? Boolean(line.starts && line.starts >= today)
    : typeof line.quantity === 'number' && Number.isInteger(line.quantity) && line.quantity >= 1 && line.quantity <= Math.min(stockFor(line), 32767)))
})
const pendingTotal = computed(() => pendingPayment.value
  ? pendingPayment.value.lines.reduce((sum, line) => sum + line.quantity * line.quotedPrice, 0) - pendingPayment.value.discount
  : 0)

function selectMember(id: number | null) {
  if (memberId.value !== id && isPlan.value) cart.value = []
  memberId.value = id
}

function inCart(id: number) {
  return cart.value.some(line => line.item.id === id)
}

function priceFor(line: CartLine) {
  return available.value.get(line.item.id)?.price ?? line.item.price
}

function stockFor(line: CartLine) {
  return available.value.get(line.item.id)?.stock ?? 0
}

function itemDetails(item: CommerceItem) {
  if (!isPlan.value) return item.category + ' · ' + item.stock + ' in stock'
  const duration = item.category + ' · ' + item.months + ' months'
  return [item.name === duration ? '' : duration, item.sessions ? item.sessions + ' PT sessions' : ''].filter(Boolean).join(' · ')
}

function add(item: CommerceItem) {
  if (!catalog.value || inCart(item.id)) return
  cart.value.push({ item, quantity: 1, starts: item.renewFrom ?? catalog.value.branch.today })
  failure.value = ''
}

function remove(id: number) {
  cart.value = cart.value.filter(line => line.item.id !== id)
  failure.value = ''
}

async function confirmPayment() {
  if (!canPay.value || !memberId.value || busy.value) return
  remember({
    kind: props.kind,
    memberId: memberId.value,
    payment: payment.value,
    discount: Number(discount.value),
    requestId: crypto.randomUUID(),
    lines: cart.value.map(line => ({ id: line.item.id, quantity: Number(line.quantity), starts: isPlan.value ? line.starts : null, quotedPrice: priceFor(line) }))
  })
  await recordPayment()
}

async function recordPayment() {
  if (!pendingPayment.value || busy.value) return
  busy.value = true
  failure.value = ''
  try {
    receipt.value = await $fetch<CommerceReceipt>('/api/commerce/checkout', { method: 'POST', body: pendingPayment.value })
    remember(null)
  } catch (error) {
    failure.value = commerceFailure(error)
    if (commerceRejected(error)) {
      remember(null)
      await refresh()
    }
  } finally {
    busy.value = false
  }
}

async function newInvoice() {
  selectMember(null)
  cart.value = []
  query.value = ''
  payment.value = 'cash'
  discount.value = 0
  receipt.value = null
  failure.value = ''
  await refresh()
}
</script>
