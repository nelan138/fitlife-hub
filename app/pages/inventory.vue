<template>
  <NuxtLayout
    name="staff"
    title="Branch inventory"
  >
    <label class="club-field">
      Branch
      <select
        v-model="selectedBranch"
        :disabled="busy"
        @change="closeForm"
      >
        <option
          v-for="option in context?.branches"
          :key="option.id"
          :value="String(option.id)"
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

    <div
      v-if="branch"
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

          <UButton
            type="button"
            color="neutral"
            variant="outline"
            :disabled="status === 'pending'"
            @click="refresh()"
          >
            <UIcon
              name="i-lucide-refresh-cw"
              class="size-4"
            />

            Refresh
          </UButton>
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
                  <UButton
                    type="button"
                    color="neutral"
                    variant="outline"
                    :disabled="busy"
                    :aria-label="'Manage ' + item.name"
                    @click="choose(item)"
                  >
                    Manage
                  </UButton>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </section>

      <section
        v-if="canManage && selected"
        ref="managementPanel"
        class="club-panel space-y-5"
        tabindex="-1"
      >
        <form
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

          <div class="flex flex-wrap gap-2">
            <UButton
              type="submit"
              color="neutral"
              :disabled="!validChange || busy"
            >
              {{ operation === 'receive' ? 'Receive stock' : 'Apply adjustment' }}
            </UButton>

            <UButton
              type="button"
              color="neutral"
              variant="outline"
              @click="closeForm"
            >
              Cancel
            </UButton>
          </div>
        </form>
      </section>
    </div>
  </NuxtLayout>
</template>

<script setup lang="ts">
import type { CommerceItem } from '#shared/types/commerce'

definePageMeta({
  middleware: 'authorization',
  roles: ['sales', 'manager'],
  staffLink: { label: 'Inventory', icon: 'i-lucide-package' }
})

const filters = usePageFilters()
const toast = useToast()
const { user } = useUserSession()
const canManage = computed(() => user.value?.role === 'manager')
const scope = filters.field('scope', 'branch', /^(branch|all)$/)
const store = useCommerceStore()
const training = useTrainingStore()
const actorKey = user.value?.role + '-' + user.value?.profileId
const { data: context, error: branchError, refresh: reloadBranches } = await usePageData('counter-branches-' + actorKey, training.branches)
const selectedBranch = filters.field('branch', String(context.value?.branches[0]?.id ?? ''))
const branch = computed(() => context.value?.branches.find(item => String(item.id) === selectedBranch.value) ?? context.value?.branches[0])
const { data: catalog, status, error, refresh } = await usePageData('inventory-' + actorKey, async () => {
  const current = branch.value
  if (!current) return { branch: { id: 0, name: '' }, items: [] }
  const items = canManage.value ? await store.inventory(current.id, scope.value === 'all') : await store.products(current.id)
  return { branch: current, items }
}, { watch: [branch, scope] })
const query = filters.field('q')
const selectedId = ref<number | null>(null)
const operation = ref<'receive' | 'adjust'>('receive')
const quantity = ref<number | string | null>(null)
const notification = ref('')
const busy = ref(false)
const managementPanel = ref<HTMLElement | null>(null)

const products = computed(() => filterCommerceItems(catalog.value?.items ?? [], query.value))
const selected = computed(() => catalog.value?.items.find(item => item.id === selectedId.value))
const validChange = computed(() => {
  const delta = quantity.value
  if (!selected.value || typeof delta !== 'number' || !Number.isInteger(delta) || delta === 0) return false
  const stock = (selected.value.stock ?? 0) + delta
  return stock >= 0 && stock <= 2147483647 && (operation.value === 'adjust' || delta > 0)
})

function choose(item: CommerceItem) {
  selectedId.value = item.id
  operation.value = 'receive'
  quantity.value = null
  notification.value = ''
  requestAnimationFrame(() => managementPanel.value?.focus())
}

function closeForm() {
  selectedId.value = null
  quantity.value = null
}

async function confirmChange() {
  if (!selected.value || !validChange.value || busy.value) return
  if (!branch.value || catalog.value?.branch.id !== branch.value.id || status.value !== 'success') return
  busy.value = true
  const item = selected.value
  try {
    await store.adjust(branch.value.id, item.id, Number(quantity.value))
    notification.value = item.name + ' stock updated.'
  } catch (error) {
    toast.add({ title: commerceRejected(error) ? commerceFailure(error) : 'Stock change status unknown. Check the refreshed balance before adjusting again.', color: 'error' })
  } finally {
    closeForm()
    await refresh()
    busy.value = false
  }
}
</script>
