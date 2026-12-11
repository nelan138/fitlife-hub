<template>
  <NuxtLayout
    name="staff"
    title="Club catalog"
  >
    <nav
      aria-label="Catalog sections"
      class="flex flex-wrap gap-2"
    >
      <UButton
        v-for="item in sections"
        :key="item.key"
        type="button"
        color="neutral"
        :variant="section === item.key ? 'solid' : 'outline'"
        :aria-pressed="section === item.key"
        @click="changeSection(item.key)"
      >
        {{ item.label }}
      </UButton>
    </nav>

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
            @change="selected = ''"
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
            v-model="selected"
          >
            <option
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

      <CatalogEntryForm
        :key="section + '/' + browseBranch + '/' + selected"
        :section="section"
        :singular="singular"
        :catalog="catalog"
        :selected="selected"
        :branch-id="browseBranch"
        :busy="busy"
        @submit="save"
        @invalid="toast.add({ title: $event, color: 'error' })"
      />
    </section>
  </NuxtLayout>
</template>

<script setup lang="ts">
import type { CatalogInput } from '#shared/catalog-input'
import type { CatalogSection } from '#shared/types/catalog'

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
const current = computed(() => sections.find(item => item.key === section.value)!)
const heading = computed(() => current.value.label)
const singular = computed(() => current.value.item)
const options = computed(() => (catalog.value?.[section.value] ?? [])
  .filter(row => section.value !== 'plans' || ('branchId' in row && row.branchId === browseBranch.value))
  .map(row => ({ key: String('id' in row ? row.id : row.name), name: row.name })))

function changeSection(key: CatalogSection) {
  section.value = key
  selected.value = options.value[0]?.key ?? ''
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
