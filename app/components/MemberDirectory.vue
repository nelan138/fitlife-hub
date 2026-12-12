<template>
  <section class="space-y-5">
    <fieldset class="flex flex-wrap gap-1">
      <legend class="sr-only">
        Filter member pages
      </legend>

      <label
        v-for="category in categories"
        :key="category.label"
        class="inline-flex min-h-11 cursor-pointer items-center gap-1.5 rounded-full px-2.5 text-xs font-semibold text-muted has-checked:bg-elevated has-checked:text-highlighted has-focus-visible:outline-2 sm:gap-2 sm:px-4 sm:text-sm"
      >
        <input
          v-model="filter"
          type="radio"
          name="category"
          :value="category.label"
          class="sr-only"
        >

        <UIcon
          :name="category.icon"
          class="size-4"
        />

        {{ category.label }}
      </label>
    </fieldset>

    <form
      role="search"
      class="flex items-center rounded-full bg-elevated px-2 py-1.5 focus-within:ring-2 focus-within:ring-primary"
      @submit.prevent="openFirst"
    >
      <label
        for="member-page-search"
        class="sr-only"
      >Search member pages</label>

      <UInput
        id="member-page-search"
        v-model.trim="query"
        type="search"
        placeholder="Find a member page…"
        variant="none"
        class="flex-1"
        :ui="{ base: 'rounded-full px-4' }"
      />

      <UButton
        type="submit"
        color="neutral"
        icon="i-lucide-search"
        :disabled="!results.length"
        class="size-11 shrink-0 px-0"
      >
        <span class="sr-only">Open first matching page</span>
      </UButton>
    </form>

    <nav
      v-if="results.length"
      class="grid gap-x-7 gap-y-6 pt-3 sm:grid-cols-2 xl:grid-cols-4"
    >
      <NuxtLink
        v-for="page in results"
        :key="page.to"
        :to="page.to"
        class="group min-w-0 rounded-xl outline-offset-4"
      >
        <div class="relative isolate aspect-[4/3] overflow-hidden rounded-xl bg-elevated">
          <NuxtImg
            v-if="page.image"
            :src="page.image"
            alt=""
            width="600"
            height="450"
            sizes="100vw sm:50vw xl:25vw"
            loading="lazy"
            class="size-full object-cover motion-safe:transition-transform motion-safe:group-hover:scale-105"
          />

          <div
            v-else-if="page.card"
            class="member-card-art"
          >
            <span class="font-display text-2xl font-extrabold uppercase italic">FitLife Hub</span>

            <span class="font-headline text-2xl font-semibold wrap-anywhere">{{ page.card.name }}</span>

            <span class="text-xs font-medium">Member ID {{ page.card.id }}</span>
          </div>

          <div
            v-else
            class="grid size-full place-items-center"
            :class="page.to.endsWith('#gate') ? 'bg-lavender' : 'bg-blush'"
          >
            <UIcon
              :name="page.icon"
              class="size-12 text-ink"
            />
          </div>
        </div>

        <div class="mt-3 flex items-start gap-2">
          <UIcon
            :name="page.icon"
            class="mt-1 size-4 shrink-0 text-rose-accent"
          />

          <div class="min-w-0 flex-1">
            <strong class="text-sm group-hover:underline">{{ page.label }}</strong>

            <p class="text-sm text-muted">{{ page.detail }}</p>
          </div>

          <UIcon
            name="i-lucide-arrow-up-right"
            class="mt-1 size-4 shrink-0"
          />
        </div>
      </NuxtLink>
    </nav>

    <div
      v-else
      class="flex flex-wrap items-center gap-4 py-5"
      role="status"
    >
      <p>No member pages match your search.</p>

      <UButton
        label="Show all pages"
        color="neutral"
        variant="outline"
        @click="reset"
      />
    </div>
  </section>
</template>

<script setup lang="ts">
interface Shortcut {
  card?: { id: number, name: string }
  category: string
  label: string
  detail: string
  to: string
  icon: string
  image: string
}

const props = defineProps<{ pages: Shortcut[] }>()
const emit = defineEmits<{ open: [destination: string] }>()
const query = ref('')
const filter = ref('All pages')

const categories = [
  { label: 'All pages', icon: 'i-lucide-layout-grid' },
  { label: 'Training', icon: 'i-lucide-calendar-days' },
  { label: 'Membership', icon: 'i-lucide-contact' }
]

const results = computed(function () {
  return props.pages.filter(function (page) {
    return (filter.value === 'All pages' || page.category === filter.value)
      && [page.label, page.detail, page.category].join(' ').toLowerCase().includes(query.value.toLowerCase())
  })
})

function openFirst() {
  if (results.value[0]) emit('open', results.value[0].to)
}

function reset() {
  query.value = ''
  filter.value = 'All pages'
}
</script>
