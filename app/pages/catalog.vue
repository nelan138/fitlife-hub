<template>
  <NuxtLayout
    name="staff"
    title="Club catalog"
  >
    <UFormField
      label="Catalog section"
      class="sm:max-w-sm"
    >
      <USelect
        :model-value="section"
        :items="sections"
        value-key="key"
        class="w-full"
        :disabled="busy || !catalog"
        @update:model-value="changeSection"
      />
    </UFormField>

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

    <ClubSection
      v-else-if="catalog"
      :title="heading"
      class="club-panel"
    >
      <div class="club-form">
        <UFormField
          v-if="section === 'plans'"
          label="Browse branch"
        >
          <USelect
            :model-value="browseBranch"
            :items="catalog.branches"
            label-key="name"
            value-key="id"
            class="w-full"
            :disabled="busy"
            @update:model-value="changeBranch"
          />
        </UFormField>

        <UFormField :label="singular">
          <USelect
            :model-value="selected || 'new'"
            :items="choices"
            label-key="name"
            value-key="key"
            class="w-full"
            :disabled="busy"
            @update:model-value="selected = $event === 'new' ? '' : $event"
          />
        </UFormField>
      </div>

      <CatalogEntryForm
        :key="section + '/' + browseBranch + '/' + selected"
        :section="section"
        :singular="singular"
        :catalog="catalog"
        :new-tier-names="newTierNames"
        :selected="selected"
        :branch-id="browseBranch"
        :busy="busy"
        @submit="save"
        @invalid="toast.add({ title: $event, color: 'error' })"
      />
    </ClubSection>
  </NuxtLayout>
</template>

<script setup lang="ts">
definePageMeta({
  middleware: 'authorization',
  roles: ['executive'],
  staffLink: { label: 'Club catalog', icon: 'i-lucide-library' }
})

const store = useCatalogStore()
const { data: catalog, error, pending, refresh } = await usePageData('catalog-catalog', store.read)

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
const { busy, run } = useClubAction()
const toast = useToast()

const current = computed(function () {
  return sections.find(function (item) {
    return item.key === section.value
  })!
})

const heading = computed(function () {
  return current.value.label
})

const singular = computed(function () {
  return current.value.item
})

const options = computed(function () {
  return (catalog.value?.[section.value] ?? [])
    .filter(function (row) {
      return section.value !== 'plans' || ('branchId' in row && row.branchId === browseBranch.value)
    })
    .map(function (row) {
      return { key: String('id' in row ? row.id : row.name), name: row.name }
    })
})

const newTierNames = computed(function () {
  return ['Silver', 'Gold', 'Platinum'].filter(function (name) {
    return !catalog.value?.tiers.some(function (tier) {
      return tier.name === name
    })
  })
})

const choices = computed(function () {
  if (section.value === 'tiers' && !newTierNames.value.length) return options.value

  const create = { key: 'new', name: 'Create a new ' + singular.value.toLowerCase() }
  return [create, ...options.value]
})

function changeSection(key: CatalogSection) {
  if (key === section.value) return

  section.value = key
  selected.value = options.value[0]?.key ?? ''
}

function changeBranch(id: number) {
  if (id === browseBranch.value) return

  browseBranch.value = id
  selected.value = ''
}

function save(input: CatalogInput) {
  return run(async function () {
    const result = await store.save(input)
    await refresh()
    if (input.section !== section.value) return
    if (input.section === 'plans') browseBranch.value = input.branchId
    selected.value = String(result.id ?? result.name)
  }, singular.value + ' saved.')
}

selected.value = options.value[0]?.key ?? ''
</script>
