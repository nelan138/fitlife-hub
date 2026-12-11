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
        <label class="club-field">
          Find a branch
          <input
            v-model.trim="query"
            type="search"
            placeholder="Branch or city"
          >
        </label>

        <ul
          v-if="matches.length"
          class="club-options"
        >
          <li
            v-for="item in matches"
            :key="item.id"
          >
            <button
              type="button"
              :aria-pressed="branch?.id === item.id"
              class="aria-pressed:bg-blush aria-pressed:font-semibold"
              @click="selected = String(item.id)"
            >
              {{ item.name }}
            </button>
          </li>
        </ul>

        <p
          v-else
          class="text-muted"
        >
          No matching branches.
        </p>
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

        <label class="club-field max-w-xs">
          Service
          <select v-model="serviceId">
            <option value="">All services</option>

            <option
              v-for="service in catalog.services"
              :key="service.id"
              :value="String(service.id)"
            >{{ service.name }}</option>
          </select>
        </label>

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
const serviceId = filters.field('service')
const normalize = (name: string) => name.toLowerCase().normalize('NFD').replace(/\p{M}/gu, '').replaceAll('đ', 'd')
const matches = computed(() => catalog.value?.branches.filter(branch => normalize(branch.name + ' ' + branch.address).includes(normalize(query.value))) ?? [])
const branch = computed(() => matches.value.find(item => String(item.id) === selected.value) ?? matches.value[0])
const plans = computed(() => catalog.value?.plans.filter(plan => plan.branchId === branch.value?.id && (!serviceId.value || serviceId.value === String(plan.serviceId))) ?? [])
</script>
