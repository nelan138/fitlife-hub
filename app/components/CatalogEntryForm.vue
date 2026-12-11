<template>
  <form
    class="club-form border-t border-default pt-5"
    @submit.prevent="save"
  >
    <label
      v-if="section !== 'tiers' || !selected"
      class="club-field"
    >
      Name
      <select
        v-if="section === 'tiers'"
        v-model="form.name"
        required
      >
        <option
          v-for="tier in ['Silver', 'Gold', 'Platinum']"
          :key="tier"
          :value="tier"
        >{{ tier }}</option>
      </select>

      <input
        v-else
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
        v-if="!selected && catalog.branches.length"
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
        max="2147483647"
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
        max="2147483647"
      >
    </label>

    <div class="flex flex-wrap items-center gap-4 sm:col-span-2">
      <UButton
        type="submit"
        color="neutral"
        :disabled="busy"
      >
        {{ busy ? 'Saving…' : 'Save ' + singular.toLowerCase() }}
      </UButton>
    </div>
  </form>
</template>

<script setup lang="ts">
import { catalogInput, type CatalogInput } from '#shared/catalog-input'
import type { CatalogSection, ClubCatalog } from '#shared/types/catalog'

const props = defineProps<{
  section: CatalogSection
  singular: string
  catalog: ClubCatalog
  selected: string
  branchId: number
  busy: boolean
}>()
const emit = defineEmits<{ submit: [input: CatalogInput], invalid: [message: string] }>()

const defaults = {
  id: null as number | null, name: '', address: '', phone: '', opens: '06:00', closes: '22:00',
  capacity: 80, template: props.catalog.branches[0]?.id, branchId: null as number | null,
  serviceId: props.catalog.services[0]?.id, months: 3, sessions: null as number | null,
  purchased: false, price: null as number | null, category: 'Phụ kiện tập luyện',
  threshold: null as number | null
}
const row = props.catalog[props.section].find(item => String('id' in item ? item.id : item.name) === props.selected)
const form = ref({ ...defaults, branchId: props.section === 'plans' ? props.branchId : null, ...row })
const personalTraining = computed(() => props.catalog.services.find(item => item.id === form.value.serviceId)?.name === 'PT 1-1')

function save() {
  const { id, name, address, phone, opens, closes, capacity, template, branchId, serviceId, months, price, sessions, category, threshold } = form.value
  const fields = {
    branches: { id, name, address, phone, opens, closes, capacity, template },
    plans: { id, name, branchId, serviceId, months, price, sessions: personalTraining.value ? sessions : null },
    products: { id, name, price, category }, services: { id, name }, tiers: { name, threshold }
  }
  const input = catalogInput.safeParse({ section: props.section, ...fields[props.section] })
  if (!input.success) return emit('invalid', input.error.issues[0]!.message)
  emit('submit', input.data)
}
</script>
