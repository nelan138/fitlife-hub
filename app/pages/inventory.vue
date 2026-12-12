<template>
  <NuxtLayout
    name="staff"
    title="Branch inventory"
  >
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
      Ask your manager to assign you to a branch before viewing inventory.
    </p>

    <div
      v-if="branch"
      class="grid items-start gap-6"
      :class="{ 'xl:grid-cols-[minmax(0,1fr)_minmax(20rem,0.55fr)]': selected }"
    >
      <ClubSection
        :title="branch.name"
        :description="status === 'success' ? products.length + (products.length === 1 ? ' product' : ' products') : undefined"
        class="club-panel min-w-0 space-y-5"
      >
        <template #actions>
          <UButton
            type="button"
            color="neutral"
            variant="outline"
            label="Refresh"
            icon="i-lucide-refresh-cw"
            :loading="status === 'pending'"
            :disabled="busy"
            @click="refresh()"
          />
        </template>

        <div class="grid gap-4 sm:grid-cols-2">
          <UFormField label="Find a product">
            <UInput
              v-model="query"
              type="search"
              placeholder="Name, category or ID"
              class="w-full"
            />
          </UFormField>

          <UFormField
            v-if="canManage"
            label="Products to show"
          >
            <USelect
              :model-value="scope"
              :items="scopes"
              :disabled="busy"
              class="w-full"
              @update:model-value="selectScope"
            />
          </UFormField>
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

        <div
          v-else-if="!products.length"
          class="space-y-3"
        >
          <p
            class="text-muted"
            role="status"
          >
            No matching products.
          </p>

          <UButton
            v-if="query"
            label="Clear search"
            color="neutral"
            variant="outline"
            @click="query = ''"
          />

          <UButton
            v-else-if="canManage && scope === 'branch'"
            label="Show all catalog products"
            color="neutral"
            variant="outline"
            @click="selectScope('all')"
          />
        </div>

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

                <th
                  scope="col"
                  class="numeric"
                >
                  Unit price
                </th>

                <th
                  scope="col"
                  class="numeric"
                >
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

                <td class="numeric">
                  {{ commerceMoney(item.price) }}
                </td>

                <td class="numeric">
                  {{ item.stocked ? item.stock : 'Not stocked' }}
                </td>

                <td v-if="canManage">
                  <UButton
                    type="button"
                    color="neutral"
                    variant="outline"
                    :disabled="busy"
                    @click="choose(item)"
                  >
                    Manage <span class="sr-only">{{ item.name }}</span>
                  </UButton>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </ClubSection>

      <section
        v-if="canManage && selected"
        ref="managementPanel"
        class="club-panel space-y-5"
        tabindex="-1"
      >
        <StockAdjustmentForm
          :key="selected.id"
          :item-name="selected.name"
          :branch-name="branch.name"
          :stock="selected.stock ?? 0"
          :busy="busy"
          @submit="confirmChange"
          @invalid="toast.add({ title: $event, color: 'error' })"
          @cancel="closeForm"
        />
      </section>
    </div>
  </NuxtLayout>
</template>

<script setup lang="ts">
definePageMeta({
  middleware: 'authorization',
  roles: ['sales', 'manager'],
  staffLink: { label: 'Inventory', icon: 'i-lucide-package' }
})

const filters = usePageFilters()
const toast = useToast()
const { user } = useUserSession()

const canManage = computed(function () {
  return user.value?.role === 'manager'
})

const scopes = [
  { label: 'Branch inventory', value: 'branch' },
  { label: 'All catalog products', value: 'all' }
]

const scope = filters.field('scope', 'branch', /^(branch|all)$/)
const store = useCommerceStore()
const stock = useBranchStock()
const training = useTrainingStore()
const actorKey = user.value?.role + '-' + user.value?.profileId
const { data: context, error: branchError, refresh: reloadBranches } = await usePageData('counter-branches-' + actorKey, training.branches)
const selectedBranch = filters.field('branch', String(context.value?.branches[0]?.id ?? ''))

const branch = computed(function () {
  return context.value?.branches.find(function (item) {
    return String(item.id) === selectedBranch.value
  }) ?? context.value?.branches[0]
})

const { data: catalog, status, error, refresh } = await usePageData('inventory-' + actorKey, async function () {
  const current = branch.value
  if (!current) return { branch: { id: 0, name: '' }, items: [] }
  const items = canManage.value ? await stock.inventory(current.id, scope.value === 'all') : await stock.products(current.id)
  return { branch: current, items }
}, { watch: [branch, scope] })

const query = filters.field('q')
const selectedId = ref<number | null>(null)
const notification = ref('')
const busy = ref(false)
const managementPanel = ref<HTMLElement | null>(null)

const products = computed(function () {
  return filterCommerceItems(catalog.value?.items ?? [], query.value)
})

const selected = computed(function () {
  return catalog.value?.items.find(function (item) {
    return item.id === selectedId.value
  })
})

function selectBranch(id: number) {
  if (branch.value?.id === id) return

  selectedBranch.value = String(id)
  notification.value = ''
  closeForm()
}

function selectScope(value: string) {
  if (scope.value === value) return

  scope.value = value
  closeForm()
}

function choose(item: CommerceItem) {
  selectedId.value = item.id
  notification.value = ''
  requestAnimationFrame(function () {
    return managementPanel.value?.focus()
  })
}

function closeForm() {
  selectedId.value = null
}

async function confirmChange(quantity: number) {
  if (!canManage.value || !selected.value || busy.value) return
  if (!branch.value || catalog.value?.branch.id !== branch.value.id || status.value !== 'success') return
  busy.value = true
  const item = selected.value
  try {
    await store.adjust(branch.value.id, item.id, quantity)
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
