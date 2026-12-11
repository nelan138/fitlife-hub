<template>
  <StaffPortal title="Branch inventory">
    <div
      class="grid items-start gap-6"
      :class="{ 'xl:grid-cols-[minmax(0,1fr)_minmax(20rem,0.55fr)]': selected }"
    >
      <section class="club-panel min-w-0 space-y-5">
        <div class="flex flex-wrap items-start justify-between gap-3">
          <div>
            <h2 class="font-headline text-xl font-semibold">
              {{ catalog?.branch.name ?? 'Product stock' }}
            </h2>

            <p
              v-if="catalog"
              class="text-sm text-muted"
            >
              {{ products.length }} {{ products.length === 1 ? 'product' : 'products' }}
            </p>
          </div>

          <button
            type="button"
            class="club-secondary"
            :disabled="status === 'pending'"
            @click="refresh()"
          >
            <UIcon
              name="i-lucide-refresh-cw"
              class="size-4"
            />

            Refresh
          </button>
        </div>

        <div class="grid gap-4 sm:grid-cols-2">
          <label class="club-field">
            Find a product
            <input
              v-model="query"
              type="search"
              placeholder="Name, category or ID"
            >
          </label>

          <label
            v-if="canManage"
            class="club-field"
          >
            Products to show
            <select v-model="scope">
              <option value="branch">Branch inventory</option>

              <option value="all">All catalog products</option>
            </select>
          </label>
        </div>

        <p
          v-if="notification"
          class="text-sm font-medium text-success"
          role="status"
        >
          {{ notification }}
        </p>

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
          Loading inventory…
        </p>

        <p
          v-else-if="!products.length"
          class="text-muted"
          role="status"
        >
          No matching products.
        </p>

        <div
          v-else
          class="club-table-wrap"
        >
          <table class="club-table">
            <caption class="sr-only">
              Branch prices and stock levels
            </caption>

            <thead>
              <tr>
                <th scope="col">
                  Product
                </th>

                <th scope="col">
                  Unit price
                </th>

                <th scope="col">
                  On hand
                </th>

                <th
                  v-if="canManage"
                  scope="col"
                >
                  <span class="sr-only">Actions</span>
                </th>
              </tr>
            </thead>

            <tbody>
              <tr
                v-for="item in products"
                :key="item.id"
              >
                <td>
                  <strong>{{ item.name }}</strong>

                  <p class="text-xs text-muted">
                    #{{ item.id }} · {{ item.category }}
                  </p>
                </td>

                <td>{{ commerceMoney(item.price) }}</td>

                <td>{{ item.stocked ? item.stock : 'Not stocked' }}</td>

                <td v-if="canManage">
                  <button
                    type="button"
                    class="club-secondary"
                    :disabled="busy || !!pendingChange"
                    :aria-label="'Manage ' + item.name"
                    @click="choose(item)"
                  >
                    Manage
                  </button>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </section>

      <section
        v-if="canManage && (selected || pendingChange)"
        ref="managementPanel"
        class="club-panel space-y-5"
        tabindex="-1"
      >
        <template v-if="pendingChange">
          <h2 class="font-headline text-xl font-semibold">
            {{ busy ? 'Updating stock…' : 'Confirm stock change' }}
          </h2>

          <p>Product #{{ pendingChange.productId }} · {{ pendingChange.delta > 0 ? '+' : '' }}{{ pendingChange.delta }} units</p>

          <p
            v-if="failure"
            class="text-error"
            role="alert"
          >
            {{ failure }}
          </p>

          <button
            type="button"
            class="club-button"
            :disabled="busy"
            @click="save"
          >
            {{ busy ? 'Please wait…' : 'Check this change' }}
          </button>
        </template>

        <form
          v-else-if="selected"
          class="space-y-4"
          @submit.prevent="confirmChange"
        >
          <div class="space-y-1">
            <h2 class="font-headline text-xl font-semibold">
              {{ selected.name }}
            </h2>

            <p class="text-sm text-muted">
              {{ selected.stock ?? 0 }} units on hand · {{ catalog?.branch.name }}
            </p>
          </div>

          <label class="club-field">
            Stock operation
            <select
              v-model="operation"
              @change="quantity = null"
            >
              <option value="receive">Receive stock</option>

              <option value="adjust">Adjust stock</option>
            </select>
          </label>

          <label class="club-field">
            {{ operation === 'receive' ? 'Units received' : 'Quantity change (+ or −)' }}
            <input
              v-model.number="quantity"
              type="number"
              :min="operation === 'receive' ? 1 : -(selected.stock ?? 0)"
              :max="2147483647 - (selected.stock ?? 0)"
              step="1"
              required
            >
          </label>

          <p
            v-if="validChange"
            class="text-sm"
          >
            Projected stock <strong>{{ (selected.stock ?? 0) + Number(quantity) }} units</strong>
          </p>

          <p
            v-if="failure"
            class="text-sm text-error"
            role="alert"
          >
            {{ failure }}
          </p>

          <div class="flex flex-wrap gap-2">
            <button
              type="submit"
              class="club-button"
              :disabled="!validChange || busy"
            >
              {{ operation === 'receive' ? 'Receive stock' : 'Apply adjustment' }}
            </button>

            <button
              type="button"
              class="club-secondary"
              @click="closeForm"
            >
              Cancel
            </button>
          </div>
        </form>
      </section>
    </div>
  </StaffPortal>
</template>

<script setup lang="ts">
import type { CommerceCatalog, CommerceItem } from '#shared/types/commerce'

definePageMeta({
  middleware: 'authorization',
  roles: ['sales', 'manager'],
  staffLink: { label: 'Inventory', icon: 'i-lucide-package' }
})

interface StockChange { productId: number, kind: 'receive' | 'adjust', delta: number, requestId: string }

const { user } = useUserSession()
const canManage = computed(() => user.value?.role === 'manager')
const scope = ref('branch')
const { data: catalog, status, error, refresh } = await useFetch<CommerceCatalog>('/api/commerce/inventory', {
  query: computed(() => ({ includeUnstocked: canManage.value && scope.value === 'all' }))
})
const query = ref('')
const selectedId = ref<number | null>(null)
const operation = ref<'receive' | 'adjust'>('receive')
const quantity = ref<number | string | null>(null)
const notification = ref('')
const failure = ref('')
const busy = ref(false)
const managementPanel = useTemplateRef('managementPanel')
const { pending: pendingChange, remember } = usePendingCommerceRequest<StockChange>('stock:' + user.value?.profileId)

const products = computed(() => filterCommerceItems(catalog.value?.items ?? [], query.value))
const selected = computed(() => catalog.value?.items.find(item => item.id === selectedId.value))
const validChange = computed(() => {
  const delta = quantity.value
  if (!selected.value || typeof delta !== 'number' || !Number.isInteger(delta) || delta === 0) return false
  const stock = (selected.value.stock ?? 0) + delta
  return stock >= 0 && stock <= 2147483647 && (operation.value === 'adjust' || delta > 0)
})

async function choose(item: CommerceItem) {
  selectedId.value = item.id
  operation.value = 'receive'
  quantity.value = null
  notification.value = ''
  failure.value = ''
  await nextTick()
  managementPanel.value?.focus()
}

function closeForm() {
  selectedId.value = null
  quantity.value = null
  failure.value = ''
}

async function confirmChange() {
  if (!selected.value || !validChange.value || busy.value) return
  remember({ productId: selected.value.id, kind: operation.value, delta: Number(quantity.value), requestId: crypto.randomUUID() })
  await save()
}

async function save() {
  if (!pendingChange.value || busy.value) return
  busy.value = true
  failure.value = ''
  try {
    const change = pendingChange.value
    const result = await $fetch<{ id: number, stock: number }>('/api/commerce/inventory', { method: 'POST', body: change })
    const name = catalog.value?.items.find(item => item.id === change.productId)?.name ?? 'Product #' + change.productId
    notification.value = name + ' updated to ' + result.stock + ' units.'
    remember(null)
    closeForm()
    await refresh()
  } catch (err) {
    failure.value = commerceFailure(err)
    if (commerceRejected(err)) {
      const id = pendingChange.value?.productId
      remember(null)
      await refresh()
      if (id) selectedId.value = id
    }
  } finally {
    busy.value = false
  }
}
</script>
