<template>
  <NuxtLayout
    name="member"
    title="Branches and plans"
  >
    <UButton
      v-if="error"
      label="Try again"
      variant="outline"
      @click="refresh()"
    />

    <USkeleton
      v-else-if="pending && !catalog"
      class="h-40 rounded-2xl"
    />

    <div
      v-else-if="catalog"
      class="grid items-start gap-6 lg:grid-cols-[minmax(15rem,1fr)_2fr]"
    >
      <section class="club-panel">
        <UFormField label="Find a branch">
          <UInput
            v-model.trim="query"
            type="search"
            placeholder="Branch or city"
          />
        </UFormField>

        <ul
          v-if="matches.length"
          class="club-options"
        >
          <li
            v-for="item in matches"
            :key="item.id"
          >
            <label class="flex min-h-11 cursor-pointer items-center gap-3 px-4 py-3 text-sm hover:bg-blush has-checked:bg-blush has-checked:font-semibold has-focus-visible:outline-2">
              <input
                v-model="activeBranch"
                type="radio"
                name="branch"
                :value="String(item.id)"
                class="sr-only"
              >

              {{ item.name }}
            </label>
          </li>
        </ul>

        <p
          v-else
          class="text-muted"
        >
          No matching branches.
        </p>

        <UButton
          v-if="query && !matches.length"
          label="Clear search"
          color="neutral"
          variant="outline"
          @click="query = ''"
        />
      </section>

      <section
        v-if="branch"
        class="club-panel"
      >
        <div class="space-y-2">
          <h2 class="font-headline text-3xl font-semibold">
            {{ branch.name }}
          </h2>

          <p>{{ branch.address }}</p>

          <p class="text-sm text-muted">
            {{ branch.opens }}–{{ branch.closes }} daily · {{ branch.phone }}
          </p>
        </div>

        <UFormField
          label="Service"
          class="max-w-xs"
        >
          <USelect
            v-model="serviceId"
            :items="services"
          />
        </UFormField>

        <ul
          v-if="plans.length"
          class="divide-y divide-default"
        >
          <li
            v-for="plan in plans"
            :key="plan.id"
            class="flex flex-wrap items-center justify-between gap-3 py-4"
          >
            <div>
              <strong>{{ plan.name }}</strong>

              <p class="text-sm text-muted">
                {{ plan.months }} months{{ plan.sessions ? ' · ' + plan.sessions + ' personal training sessions' : '' }}
              </p>
            </div>

            <span class="font-semibold">{{ commerceMoney(plan.price) }}</span>
          </li>
        </ul>

        <p
          v-else
          class="text-muted"
        >
          No plans for this service at this branch.
        </p>

        <UButton
          v-if="serviceId !== 'all' && !plans.length"
          label="Show all services"
          color="neutral"
          variant="outline"
          @click="serviceId = 'all'"
        />
      </section>
    </div>
  </NuxtLayout>
</template>

<script setup lang="ts">
import { commerceMoney } from '~/utils/commerce'

definePageMeta({
  middleware: 'authorization',
  roles: ['member']
})

const filters = usePageFilters()
const store = useCatalogStore()
const { data: catalog, error, pending, refresh } = await usePageData('branches-catalog', store.read)
const query = filters.field('q')
const selected = filters.field('branch')
const serviceId = filters.field('service', 'all', /^[1-9]\d*$/)

const services = computed(function () {
  const items = catalog.value?.services.map(function (service) {
    return { label: service.name, value: String(service.id) }
  }) ?? []

  return [{ label: 'All services', value: 'all' }, ...items]
})

const matches = computed(function () {
  const term = normalizeSearch(query.value)

  return catalog.value?.branches.filter(function (branch) {
    return normalizeSearch(branch.name + ' ' + branch.address).includes(term)
  }) ?? []
})

const branch = computed(function () {
  return matches.value.find(function (item) {
    return String(item.id) === selected.value
  }) ?? matches.value[0]
})

const activeBranch = computed({
  get() {
    return String(branch.value?.id ?? '')
  },
  set(value: string) {
    selected.value = value
  }
})

const plans = computed(function () {
  return catalog.value?.plans.filter(function (plan) {
    return plan.branchId === branch.value?.id && (serviceId.value === 'all' || serviceId.value === String(plan.serviceId))
  }) ?? []
})
</script>
