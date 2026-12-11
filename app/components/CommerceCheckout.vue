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

        <UButton
          color="neutral"
          type="submit"
          :disabled="!canPay || busy"
        >
          <UIcon
            name="i-lucide-receipt"
            class="size-4"
          />

          Confirm payment
        </UButton>
      </form>
    </div>
  </div>
</template>

<script setup lang="ts">
import type { CommerceItem, CommerceKind, CommerceReceipt, PaymentMethod } from '#shared/types/commerce'

interface CartLine { item: CommerceItem, quantity: number | string, starts: string }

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
const discount = ref<number | string>(0)
const payment = ref<PaymentMethod>('cash')
const receipt = ref<CommerceReceipt | null>(null)
const busy = ref(false)
const createdId = ref<number | null>(null)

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
}

function remove(id: number) {
  cart.value = cart.value.filter(line => line.item.id !== id)
}

async function confirmPayment() {
  if (!canPay.value || !memberId.value || busy.value) return
  if (!branch.value || catalog.value?.branch.id !== branch.value.id) return
  busy.value = true
  const header = { memberId: memberId.value, branchId: branch.value.id, discount: Number(discount.value),
    paymentMethod: ({ cash: 'Tiền mặt', card: 'Thẻ', vnpay: 'VNPay' } as const)[payment.value] }
  try {
    const result = await store.create(isPlan.value
      ? { ...header, kind: 'Gói dịch vụ', items: cart.value.map(line => ({ planId: line.item.id, startDate: line.starts })) }
      : { ...header, kind: 'Sản phẩm', items: cart.value.map(line => ({ productId: line.item.id, quantity: Number(line.quantity) })) })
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
  payment.value = 'cash'
  discount.value = 0
  receipt.value = null
  await refresh()
}
</script>
