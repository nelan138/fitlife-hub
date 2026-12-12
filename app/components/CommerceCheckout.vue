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

      <CommerceReceipt
        :receipt="receipt"
        @print="printCommerceReceipt"
      />
    </template>

    <ClubSection
      v-else-if="createdId"
      title="Payment recorded"
      :description="'Invoice #' + createdId"
      class="club-panel"
    >
      <USkeleton
        v-if="busy"
        class="h-64 rounded-3xl"
      />

      <UButton
        type="button"
        color="neutral"
        variant="outline"
        :loading="busy"
        @click="loadReceipt"
      >
        View receipt
      </UButton>
    </ClubSection>

    <div v-else>
      <UFormField
        v-if="branch"
        label="Branch"
      >
        <USelect
          :model-value="branch.id"
          :items="context?.branches"
          value-key="id"
          label-key="name"
          class="w-full"
          :disabled="busy"
          @update:model-value="selectBranch"
        />
      </UFormField>

      <UButton
        v-if="branchError"
        label="Reload branches"
        variant="outline"
        @click="reloadBranches()"
      />

      <p v-else-if="!branch">
        Ask your manager to assign you to a branch before checkout.
      </p>
    </div>

    <UButton
      v-if="createdId"
      type="button"
      color="neutral"
      variant="outline"
      :disabled="busy"
      @click="newInvoice"
    >
      Start another invoice
    </UButton>

    <div
      v-else-if="branch"
      class="grid items-start gap-6 xl:grid-cols-[minmax(0,1fr)_minmax(22rem,0.85fr)]"
    >
      <div class="min-w-0 space-y-6">
        <ClubSection
          title="Member"
          class="club-panel"
        >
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
        </ClubSection>

        <ClubSection
          :title="isPlan ? 'Service plans' : 'Products'"
          :description="branch.name"
          class="club-panel"
        >
          <template #actions>
            <UButton
              color="neutral"
              variant="outline"
              type="button"
              icon="i-lucide-refresh-cw"
              label="Refresh"
              :loading="loading"
              :disabled="busy"
              @click="refresh()"
            />
          </template>

          <UFormField :label="isPlan ? 'Find a plan' : 'Find a product'">
            <UInput
              v-model="query"
              type="search"
              placeholder="Name, category or ID"
              class="w-full"
            />
          </UFormField>

          <UButton
            v-if="catalogError"
            label="Reload catalog"
            variant="outline"
            @click="refresh()"
          />

          <USkeleton
            v-else-if="loading"
            class="h-48 rounded-2xl"
          />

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
                :disabled="busy || inCart(item.id) || (!isPlan && !item.stock) || (isPlan && memberId === null)"
                @click="add(item)"
              >
                {{ inCart(item.id) ? 'Added' : item.renewFrom ? 'Renew' : 'Add' }}
                <span class="sr-only">{{ item.name }}</span>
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

          <UButton
            v-if="query && !loading && !matches.length"
            color="neutral"
            variant="outline"
            label="Clear search"
            @click="query = ''"
          />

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
        </ClubSection>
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
import type { CommerceKind } from '#shared/types/commerce'
import type { CartLine } from './CommerceInvoiceForm.vue'

const props = defineProps<{ kind: CommerceKind }>()
const { user } = useUserSession()

const isPlan = computed(function () {
  return props.kind === 'plan'
})

const memberId = ref<number | null>(null)
const toast = useToast()
const store = useCommerceStore()
const stock = useBranchStock()
const training = useTrainingStore()
const actorKey = user.value?.role + '-' + user.value?.profileId
const { data: context, error: branchError, refresh: reloadBranches } = await usePageData('counter-branches-' + actorKey, training.branches)
const selectedBranch = ref<number>()

const branch = computed(function () {
  return context.value?.branches.find(function (item) {
    return item.id === selectedBranch.value
  }) ?? context.value?.branches[0]
})

const { data: catalog, status, error: catalogError, refresh } = await usePageData(
  'checkout-' + actorKey + '-' + props.kind, async function () {
    const current = branch.value
    if (!current || !context.value) return { branch: { id: 0, name: '', today: '' }, items: [] }
    const items = isPlan.value ? await store.plans(current.id, memberId.value ?? undefined) : await stock.products(current.id)
    return { branch: { ...current, today: context.value.today }, items }
  }, { watch: [branch, memberId] }
)

const query = ref('')
const cart = ref<CartLine[]>([])
const receipt = ref<CommerceReceipt | null>(null)
const busy = ref(false)
const createdId = ref<number | null>(null)

const matches = computed(function () {
  return filterCommerceItems(catalog.value?.items ?? [], query.value)
})

const available = computed(function () {
  return new Map(catalog.value?.items.map(function (item) {
    return [item.id, item]
  }) ?? [])
})

const loading = computed(function () {
  return status.value === 'pending'
})

const lines = computed(function () {
  return cart.value.map(function (line) {
    const item = available.value.get(line.item.id)
    return { ...line, available: Boolean(item), stock: item?.stock ?? 0, price: item?.price ?? line.item.price }
  })
})

function selectBranch(id: number) {
  if (branch.value?.id === id) return

  selectedBranch.value = id
  cart.value = []
}

function selectMember(id: number | null) {
  if (memberId.value !== id && isPlan.value) cart.value = []
  memberId.value = id
}

function inCart(id: number) {
  return cart.value.some(function (line) {
    return line.item.id === id
  })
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
  cart.value = cart.value.filter(function (line) {
    return line.item.id !== id
  })
}

function edit(line: CartLine) {
  cart.value = cart.value.map(function (item) {
    return item.item.id === line.item.id ? line : item
  })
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
    if (commerceRejected(error)) {
      toast.add({ title: commerceFailure(error), color: 'error' })
    } else {
      cart.value = []
      const description = user.value?.role === 'manager'
        ? 'Check the invoice register before starting another sale.'
        : 'Ask a manager to check the invoice register before starting another sale.'
      toast.add({ title: 'Payment status unknown', description, color: 'error' })
    }

    await refresh()
  } finally {
    busy.value = false
  }
}

async function loadReceipt() {
  if (!createdId.value) return

  busy.value = true

  try {
    receipt.value = await store.receipt(createdId.value)
  } catch (error) {
    toast.add({ title: commerceFailure(error), color: 'error' })
  } finally {
    busy.value = false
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
