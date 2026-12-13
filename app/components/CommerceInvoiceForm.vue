<template>
  <form
    id="checkout-invoice"
    class="club-panel min-w-0 space-y-5"
    novalidate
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

          <UButton
            type="button"
            color="error"
            variant="link"
            :disabled="busy"
            @click="emit('remove', line.item.id)"
          >
            Remove <span class="sr-only">{{ line.item.name }}</span>
          </UButton>
        </div>

        <UFormField
          v-if="isPlan"
          label="Start date"
          required
        >
          <UInput
            :model-value="line.starts"
            type="date"
            :min="today"
            :disabled="busy"
            class="w-full"
            required
            @update:model-value="emit('edit', { ...line, starts: String($event) })"
          />
        </UFormField>

        <UFormField
          v-else
          label="Quantity"
          :hint="line.stock + ' in stock'"
          required
        >
          <UInput
            :model-value="String(line.quantity)"
            type="number"
            inputmode="numeric"
            min="1"
            :max="Math.min(line.stock, 32767)"
            step="1"
            required
            :disabled="busy"
            class="w-full"
            @update:model-value="emit('edit', { ...line, quantity: $event === '' ? '' : Number($event) })"
          />
        </UFormField>

        <div class="flex flex-wrap justify-between gap-3 text-sm">
          <span class="text-muted">Line total</span>

          <strong>{{ commerceMoney(line.price * Number(line.quantity)) }}</strong>
        </div>
      </li>
    </ul>

    <UFormField
      label="Discount (VND)"
      required
    >
      <UInput
        v-model.number="discount"
        type="number"
        inputmode="numeric"
        min="0"
        :max="subtotal"
        step="1"
        required
        :disabled="busy"
        class="w-full"
      />
    </UFormField>

    <UFormField label="Payment method">
      <USelect
        v-model="payment"
        :items="payments"
        :disabled="busy"
        class="w-full"
      />
    </UFormField>

    <p class="text-sm text-muted">
      Confirm after collecting payment at the counter.
    </p>

    <dl class="grid grid-cols-[1fr_auto] gap-x-4 gap-y-2 rounded-2xl bg-blush p-4 text-sm text-ink">
      <dt>Subtotal</dt>

      <dd class="text-right tabular-nums">
        {{ commerceMoney(subtotal) }}
      </dd>

      <dt class="text-lg font-semibold">
        Amount due
      </dt>

      <dd class="text-right tabular-nums text-lg font-semibold">
        {{ commerceMoney(total) }}
      </dd>

      <dt>Loyalty points</dt>

      <dd class="text-right tabular-nums">
        {{ Math.floor(total / 100000) }}
      </dd>
    </dl>

    <UButton
      color="neutral"
      type="submit"
      icon="i-lucide-receipt"
      label="Confirm payment"
      :loading="busy"
      :disabled="!ready || !cart.length || !memberId"
    />
  </form>
</template>

<script setup lang="ts">
import { invoiceRequest } from '#shared/club-input'

export interface CartLine {
  item: CommerceItem
  quantity: number | ''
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

const payments: { label: string, value: PaymentMethod }[] = [
  { label: 'Cash', value: 'cash' },
  { label: 'Card', value: 'card' },
  { label: 'VNPay', value: 'vnpay' }
]

const discount = ref<number | string>(0)
const payment = ref<PaymentMethod>('cash')

const subtotal = computed(function () {
  return props.cart.reduce(function (sum, line) {
    return sum + line.price * Number(line.quantity)
  }, 0)
})

const total = computed(function () {
  return Math.max(0, subtotal.value - Number(discount.value))
})

function confirmPayment() {
  if (props.busy || !props.ready || !props.memberId || !props.today || !props.cart.length) return

  for (const line of props.cart) {
    if (!line.available)
      return emit('invalid', 'Remove ' + line.item.name + ' from this invoice. It is no longer available.')

    if (props.isPlan && line.starts < props.today)
      return emit('invalid', 'Choose today or a later start date for ' + line.item.name + '.')

    if (!props.isPlan && (line.quantity === '' || !Number.isInteger(line.quantity) || line.quantity < 1 || line.quantity > Math.min(line.stock, 32767)))
      return emit('invalid', 'Check the quantity for ' + line.item.name + ' against the available stock.')
  }

  if (typeof discount.value !== 'number' || !Number.isSafeInteger(discount.value) || discount.value < 0 || discount.value > subtotal.value)
    return emit('invalid', 'Enter a whole-number discount between zero and the subtotal.')

  const header = {
    memberId: props.memberId,
    branchId: props.branchId,
    discount: discount.value,
    paymentMethod: { cash: 'Tiền mặt', card: 'Thẻ', vnpay: 'VNPay' }[payment.value]
  }

  const items = props.cart.map(function (line) {
    if (props.isPlan) return { planId: line.item.id, startDate: line.starts }
    return { productId: line.item.id, quantity: line.quantity }
  })

  const kind = props.isPlan ? 'Gói dịch vụ' : 'Sản phẩm'
  const input = invoiceRequest.safeParse({ ...header, kind, items })
  if (!input.success) return emit('invalid', input.error.issues[0]!.message)
  emit('submit', input.data)
}
</script>
