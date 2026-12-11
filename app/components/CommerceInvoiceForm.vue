<template>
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
              {{ commerceMoney(line.price) }} each
            </p>
          </div>

          <button
            type="button"
            class="text-sm font-semibold text-rose-accent underline"
            :aria-label="'Remove ' + line.item.name"
            @click="emit('remove', line.item.id)"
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
            :value="line.starts"
            type="date"
            :min="today"
            required
            @input="emit('edit', { ...line, starts: ($event.target as HTMLInputElement).value })"
          >
        </label>

        <label
          v-else
          class="club-field"
        >
          Quantity
          <input
            :value="line.quantity"
            type="number"
            inputmode="numeric"
            min="1"
            :max="Math.min(line.stock, 32767)"
            step="1"
            required
            @input="emit('edit', { ...line, quantity: ($event.target as HTMLInputElement).valueAsNumber })"
          >
        </label>

        <div class="flex flex-wrap justify-between gap-3 text-sm">
          <span class="text-muted">Line total</span>

          <strong>{{ commerceMoney(line.price * Number(line.quantity)) }}</strong>
        </div>

        <p
          v-if="!line.available || (!isPlan && line.stock < Number(line.quantity))"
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
</template>

<script setup lang="ts">
import type { CommerceItem, PaymentMethod } from '#shared/types/commerce'
import type { InvoiceRequest } from '#shared/types/club'
import { invoiceRequest } from '#shared/club-input'

export interface CartLine {
  item: CommerceItem
  quantity: number
  starts: string
}

const props = defineProps<{
  cart: (CartLine & { available: boolean, stock: number, price: number })[]
  memberId: number | null
  branchId: number
  isPlan: boolean
  busy: boolean
  ready: boolean
  today?: string
}>()
const emit = defineEmits<{
  edit: [line: CartLine]
  remove: [id: number]
  submit: [input: InvoiceRequest]
  invalid: [message: string]
}>()
const discount = ref<number | string>(0)
const payment = ref<PaymentMethod>('cash')
const subtotal = computed(() => props.cart.reduce((sum, line) => sum + line.price * (line.quantity || 0), 0))
const total = computed(() => Math.max(0, subtotal.value - Number(discount.value)))
const canPay = computed(() => {
  if (!props.memberId || !props.today || !props.cart.length || !props.ready) return false
  if (typeof discount.value !== 'number' || !Number.isSafeInteger(discount.value) || discount.value < 0 || discount.value > subtotal.value) return false
  return props.cart.every(line => line.available && (props.isPlan
    ? line.starts >= props.today!
    : Number.isInteger(line.quantity) && line.quantity >= 1 && line.quantity <= Math.min(line.stock, 32767)))
})

function confirmPayment() {
  if (props.busy || !canPay.value) return
  const header = {
    memberId: props.memberId,
    branchId: props.branchId,
    discount: discount.value,
    paymentMethod: { cash: 'Tiền mặt', card: 'Thẻ', vnpay: 'VNPay' }[payment.value]
  }
  const input = invoiceRequest.safeParse(props.isPlan
    ? { ...header, kind: 'Gói dịch vụ', items: props.cart.map(line => ({ planId: line.item.id, startDate: line.starts })) }
    : { ...header, kind: 'Sản phẩm', items: props.cart.map(line => ({ productId: line.item.id, quantity: line.quantity })) })
  if (!input.success) return emit('invalid', input.error.issues[0]!.message)
  emit('submit', input.data)
}
</script>
