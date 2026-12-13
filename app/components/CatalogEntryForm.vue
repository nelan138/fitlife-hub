<template>
  <form
    class="club-form border-t border-default pt-5"
    novalidate
    @submit.prevent="save"
  >
    <UFormField
      v-if="section !== 'tiers' || !selected"
      label="Name"
      required
    >
      <USelect
        v-if="section === 'tiers'"
        v-model="form.name"
        :items="newTierNames"
        placeholder="Choose a tier"
        class="w-full"
        required
      />

      <UInput
        v-else
        v-model.trim="form.name"
        required
        class="w-full"
        :maxlength="section === 'services' ? 50 : 100"
      />
    </UFormField>

    <template v-if="section === 'branches'">
      <UFormField
        label="Address"
        required
      >
        <UInput
          v-model.trim="form.address"
          class="w-full"
          required
          maxlength="200"
        />
      </UFormField>

      <UFormField
        label="Phone"
        required
      >
        <UInput
          v-model="form.phone"
          class="w-full"
          required
          type="tel"
          maxlength="10"
          pattern="[0-9]{10}"
          title="10 digits"
        />
      </UFormField>

      <UFormField
        label="Capacity"
        required
      >
        <UInput
          v-model.number="form.capacity"
          class="w-full"
          required
          type="number"
          min="1"
          max="32767"
        />
      </UFormField>

      <UFormField
        label="Opening time"
        required
      >
        <UInput
          v-model="form.opens"
          class="w-full"
          required
          type="time"
        />
      </UFormField>

      <UFormField
        label="Closing time"
        required
      >
        <UInput
          v-model="form.closes"
          class="w-full"
          required
          type="time"
        />
      </UFormField>

      <UFormField
        v-if="!selected && catalog.branches.length"
        label="Copy starting plans from"
        required
      >
        <USelect
          v-model="form.template"
          :items="catalog.branches"
          label-key="name"
          value-key="id"
          class="w-full"
          required
        />
      </UFormField>
    </template>

    <template v-if="section === 'plans'">
      <UFormField
        label="Branch"
        required
      >
        <USelect
          v-model="form.branchId"
          :items="catalog.branches"
          label-key="name"
          value-key="id"
          :disabled="form.purchased"
          class="w-full"
          required
        />
      </UFormField>

      <UFormField
        label="Service"
        required
      >
        <USelect
          v-model="form.serviceId"
          :items="catalog.services"
          label-key="name"
          value-key="id"
          :disabled="form.purchased"
          class="w-full"
          required
        />
      </UFormField>

      <UFormField
        label="Duration (months)"
        required
      >
        <USelect
          v-model="form.months"
          :items="[3, 6, 12]"
          :disabled="form.purchased"
          class="w-full"
          required
        />
      </UFormField>

      <UFormField
        v-if="personalTraining"
        label="PT sessions"
        required
      >
        <UInput
          v-model.number="form.sessions"
          :disabled="form.purchased"
          type="number"
          min="1"
          max="255"
          required
          class="w-full"
        />
      </UFormField>

      <p
        v-if="form.purchased"
        class="text-sm text-muted sm:col-span-2"
      >
        Members already own this plan. Its branch, service, duration and PT allowance are fixed.
      </p>
    </template>

    <UFormField
      v-if="section === 'products'"
      label="Category"
      required
    >
      <USelect
        v-model="form.category"
        :items="categories"
        required
        class="w-full"
      />
    </UFormField>

    <UFormField
      v-if="section === 'products' || section === 'plans'"
      :label="section === 'products' ? 'Base price (VND)' : 'Plan price (VND)'"
      required
    >
      <UInput
        v-model.number="form.price"
        required
        type="number"
        min="1"
        max="2147483647"
        class="w-full"
      />
    </UFormField>

    <UFormField
      v-if="section === 'tiers'"
      label="Minimum 12-month spend (VND)"
      required
    >
      <UInput
        v-model.number="form.threshold"
        required
        type="number"
        min="1"
        max="2147483647"
        class="w-full"
      />
    </UFormField>

    <div class="flex flex-wrap items-center gap-4 sm:col-span-2">
      <UButton
        type="submit"
        color="neutral"
        :loading="busy"
      >
        Save {{ singular.toLowerCase() }}
      </UButton>
    </div>
  </form>
</template>

<script setup lang="ts">
import type { CatalogSection, ClubCatalog } from '#shared/types/catalog'
import { catalogInput } from '#shared/catalog-input'

const props = defineProps<{
  section: CatalogSection
  singular: string
  catalog: ClubCatalog
  newTierNames: string[]
  selected: string
  branchId: number
  busy: boolean
}>()

const emit = defineEmits<{ submit: [input: CatalogInput], invalid: [message: string] }>()

const categories = [
  { label: 'Supplement', value: 'Thực phẩm bổ sung' },
  { label: 'Training accessory', value: 'Phụ kiện tập luyện' }
]

const defaults = {
  id: null as number | null, name: '', address: '', phone: '', opens: '06:00', closes: '22:00',
  capacity: 80, template: props.catalog.branches[0]?.id, branchId: props.branchId,
  serviceId: props.catalog.services[0]?.id, months: 3, sessions: null as number | null,
  purchased: false, price: null as number | null, category: 'Phụ kiện tập luyện',
  threshold: null as number | null
}

const row = props.catalog[props.section].find(function (item) {
  return String('id' in item ? item.id : item.name) === props.selected
})

const form = ref({ ...defaults, ...row })

const personalTraining = computed(function () {
  return props.catalog.services.find(function (item) {
    return item.id === form.value.serviceId
  })?.name === 'PT 1-1'
})

function save() {
  if (props.busy) return

  if (props.section === 'tiers') {
    if (props.selected && form.value.name !== props.selected)
      return emit('invalid', 'Select the tier you want to edit.')

    if (!props.selected && !props.newTierNames.includes(form.value.name))
      return emit('invalid', 'Choose a new membership tier.')
  }

  if (personalTraining.value && props.section === 'plans' && !form.value.sessions)
    return emit('invalid', 'Enter the number of PT sessions.')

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
