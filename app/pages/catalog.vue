<template>
  <StaffPortal title="Club catalog">
    <nav
      aria-label="Catalog sections"
      class="flex flex-wrap gap-2"
    >
      <button
        v-for="item in sections"
        :key="item.key"
        type="button"
        :class="section === item.key ? 'club-button' : 'club-secondary'"
        :aria-pressed="section === item.key"
        @click="changeSection(item.key)"
      >
        {{ item.label }}
      </button>
    </nav>

    <p
      v-if="error"
      role="alert"
    >
      Couldn’t load the catalog.
      <button
        type="button"
        class="club-secondary"
        @click="refresh()"
      >
        Try again
      </button>
    </p>

    <section
      v-else-if="catalog"
      class="club-panel"
    >
      <h2 class="font-headline text-2xl font-semibold">
        {{ heading }}
      </h2>

      <div class="club-form">
        <label
          v-if="section === 'plans'"
          class="club-field"
        >
          Browse branch
          <select
            v-model="browseBranch"
            @change="choose('')"
          >
            <option
              v-for="branch in catalog.branches"
              :key="branch.id"
              :value="branch.id"
            >{{ branch.name }}</option>
          </select>
        </label>

        <label class="club-field">
          {{ singular }}
          <select
            :value="selected"
            @change="choose(($event.target as HTMLSelectElement).value)"
          >
            <option
              v-if="section !== 'tiers'"
              value=""
            >Create a new {{ singular.toLowerCase() }}</option>

            <option
              v-for="item in options"
              :key="item.key"
              :value="item.key"
            >{{ item.name }}</option>
          </select>
        </label>
      </div>

      <form
        class="club-form border-t border-default pt-5"
        @submit.prevent="save"
      >
        <label
          v-if="section !== 'tiers'"
          class="club-field"
        >
          Name
          <input
            v-model.trim="form.name"
            required
            :maxlength="section === 'services' ? 50 : 100"
          >
        </label>

        <template v-if="section === 'branches'">
          <label class="club-field">
            Address
            <input
              v-model.trim="form.address"
              required
              maxlength="200"
            >
          </label>

          <label class="club-field">
            Phone
            <input
              v-model="form.phone"
              required
              type="tel"
              maxlength="10"
              pattern="[0-9]{10}"
              title="10 digits"
            >
          </label>

          <label class="club-field">
            Capacity
            <input
              v-model.number="form.capacity"
              required
              type="number"
              min="1"
              max="32767"
            >
          </label>

          <label class="club-field">
            Opening time
            <input
              v-model="form.opens"
              required
              type="time"
            >
          </label>

          <label class="club-field">
            Closing time
            <input
              v-model="form.closes"
              required
              type="time"
            >
          </label>

          <label
            v-if="!selected"
            class="club-field"
          >
            Copy starting plans from
            <select
              v-model="form.template"
              required
            >
              <option
                v-for="branch in catalog.branches"
                :key="branch.id"
                :value="branch.id"
              >{{ branch.name }}</option>
            </select>
          </label>
        </template>

        <template v-if="section === 'plans'">
          <label class="club-field">
            Branch
            <select
              v-model="form.branchId"
              :disabled="form.purchased"
              required
            >
              <option
                v-for="branch in catalog.branches"
                :key="branch.id"
                :value="branch.id"
              >{{ branch.name }}</option>
            </select>
          </label>

          <label class="club-field">
            Service
            <select
              v-model="form.serviceId"
              :disabled="form.purchased"
              required
            >
              <option
                v-for="service in catalog.services"
                :key="service.id"
                :value="service.id"
              >{{ service.name }}</option>
            </select>
          </label>

          <label class="club-field">
            Duration
            <select
              v-model="form.months"
              :disabled="form.purchased"
              required
            >
              <option
                v-for="months in [3, 6, 12]"
                :key="months"
                :value="months"
              >{{ months }} months</option>
            </select>
          </label>

          <label
            v-if="personalTraining"
            class="club-field"
          >
            PT sessions
            <input
              v-model.number="form.sessions"
              :disabled="form.purchased"
              type="number"
              min="1"
              max="255"
              required
            >
          </label>

          <p
            v-if="form.purchased"
            class="text-sm text-muted sm:col-span-2"
          >
            Members already own this plan. Its branch, service, duration and PT allowance are fixed.
          </p>
        </template>

        <template v-if="section === 'products'">
          <label class="club-field">
            Category
            <select
              v-model="form.category"
              required
            >
              <option value="Thực phẩm bổ sung">Supplement</option>

              <option value="Phụ kiện tập luyện">Training accessory</option>
            </select>
          </label>

          <label class="club-field">
            Branch price override
            <select
              v-model="form.branchId"
              @change="loadBranchPrice"
            >
              <option :value="null">Branches using the base price</option>

              <option
                v-for="branch in catalog.branches"
                :key="branch.id"
                :value="branch.id"
              >{{ branch.name }}</option>
            </select>
          </label>

          <label
            v-if="form.branchId"
            class="club-field"
          >
            Price at this branch (VND)
            <input
              v-model.number="form.branchPrice"
              required
              type="number"
              min="1"
              max="999999999999"
            >
          </label>
        </template>

        <label
          v-if="section === 'products' || section === 'plans'"
          class="club-field"
        >
          {{ section === 'products' ? 'Base price (VND)' : 'Plan price (VND)' }}
          <input
            v-model.number="form.price"
            required
            type="number"
            min="1"
            max="999999999999"
          >
        </label>

        <label
          v-if="section === 'tiers'"
          class="club-field"
        >
          Minimum 12-month spend (VND)
          <input
            v-model.number="form.threshold"
            required
            type="number"
            min="1"
            max="999999999999"
          >
        </label>

        <div class="flex flex-wrap items-center gap-4 sm:col-span-2">
          <button
            type="submit"
            class="club-button"
            :disabled="busy"
          >
            {{ busy ? 'Saving…' : 'Save ' + singular.toLowerCase() }}
          </button>

          <p
            v-if="message"
            role="status"
            :class="failed ? 'text-error' : 'text-success'"
          >
            {{ message }}
          </p>
        </div>
      </form>
    </section>
  </StaffPortal>
</template>

<script setup lang="ts">
import type { CatalogSection, ClubCatalog } from '#shared/types/catalog'
import { commerceFailure } from '~/utils/commerce'

definePageMeta({
  middleware: 'authorization',
  roles: ['executive'],
  staffLink: { label: 'Club catalog', icon: 'i-lucide-library' }
})

const { data: catalog, error, refresh } = await useFetch<ClubCatalog>('/api/catalog')
const sections: { key: CatalogSection, label: string, item: string }[] = [
  { key: 'branches', label: 'Branches', item: 'Branch' },
  { key: 'services', label: 'Services', item: 'Service' },
  { key: 'plans', label: 'Service plans', item: 'Plan' },
  { key: 'products', label: 'Products', item: 'Product' },
  { key: 'tiers', label: 'Membership tiers', item: 'Tier' }
]
const section = ref<CatalogSection>('branches')
const selected = ref('')
const browseBranch = ref(catalog.value?.branches[0]?.id ?? 0)
const busy = ref(false)
const message = ref('')
const failed = ref(false)
const current = computed(() => sections.find(item => item.key === section.value)!)
const heading = computed(() => current.value.label)
const singular = computed(() => current.value.item)
const options = computed(() => (catalog.value?.[section.value] ?? [])
  .filter(row => section.value !== 'plans' || ('branchId' in row && row.branchId === browseBranch.value))
  .map(row => ({ key: String('id' in row ? row.id : row.name), name: row.name })))

function defaults() {
  return {
    id: null as number | null, name: '', address: '', phone: '', opens: '06:00', closes: '22:00',
    capacity: 80, template: catalog.value?.branches[0]?.id, branchId: null as number | null,
    serviceId: catalog.value?.services[0]?.id, months: 3, sessions: null as number | null,
    purchased: false, price: null as number | null, category: 'Phụ kiện tập luyện',
    branchPrice: null as number | null, threshold: null as number | null
  }
}
const form = reactive(defaults())
const personalTraining = computed(() => catalog.value?.services.find(item => item.id === form.serviceId)?.name === 'PT 1-1')

function choose(key: string) {
  selected.value = key
  message.value = ''
  const row = catalog.value?.[section.value].find(item => String('id' in item ? item.id : item.name) === key)
  Object.assign(form, defaults(), { branchId: section.value === 'plans' ? browseBranch.value : null }, row)
}

function changeSection(key: CatalogSection) {
  section.value = key
  choose(options.value[0]?.key ?? '')
}

function loadBranchPrice() {
  form.branchPrice = catalog.value?.prices.find(row => row.productId === form.id && row.branchId === form.branchId)?.price ?? form.price
}

async function save() {
  if (busy.value) return
  busy.value = true
  message.value = ''
  try {
    const result = await $fetch<{ id?: number, name?: string }>('/api/catalog/' + section.value, {
      method: 'POST', body: { ...form, sessions: personalTraining.value ? form.sessions : null }
    })
    await refresh()
    if (section.value === 'plans' && form.branchId) browseBranch.value = form.branchId
    choose(String(result.id ?? result.name))
    failed.value = false
    message.value = singular.value + ' saved.'
  } catch (error) {
    failed.value = true
    message.value = commerceFailure(error)
  } finally {
    busy.value = false
  }
}

choose(options.value[0]?.key ?? '')
</script>
