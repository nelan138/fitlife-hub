<template>
  <section
    aria-label="Find a member page"
    class="space-y-5"
  >
    <div
      class="flex flex-wrap gap-1"
      role="group"
      aria-label="Filter member pages"
    >
      <button
        v-for="category in categories"
        :key="category.label"
        type="button"
        :aria-pressed="filter === category.label"
        class="flex min-h-10 items-center gap-1.5 rounded-full px-2.5 text-xs sm:gap-2 sm:px-4 sm:text-sm font-semibold text-muted aria-pressed:bg-elevated aria-pressed:text-highlighted"
        @click="filter = category.label"
      >
        <UIcon
          :name="category.icon"
          class="size-4"
        />

        {{ category.label }}
      </button>
    </div>

    <form
      role="search"
      class="flex items-center rounded-full bg-elevated px-2 py-1.5 focus-within:ring-2 focus-within:ring-rose-accent"
      @submit.prevent="openFirst"
    >
      <input
        v-model.trim="query"
        type="search"
        aria-label="Search member pages"
        placeholder="Find a member page…"
        class="min-w-0 flex-1 bg-transparent px-4 py-2.5 text-base outline-none"
      >

      <button
        type="submit"
        :disabled="!results.length"
        aria-label="Open first matching page"
        class="grid size-10 shrink-0 place-items-center rounded-full bg-rose-accent text-white disabled:opacity-50"
      >
        <UIcon
          name="i-lucide-search"
          class="size-5"
        />
      </button>
    </form>

    <nav
      v-if="results.length"
      aria-label="Dashboard shortcuts"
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
            v-else-if="page.label === 'My profile'"
            class="member-card-art"
          >
            <span class="font-display text-2xl font-extrabold uppercase italic">FitLife Hub</span>

            <span class="font-headline text-2xl font-semibold wrap-anywhere">{{ data.member.name }}</span>

            <span class="text-xs font-medium">Member ID {{ data.member.id }}</span>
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
import type { MemberDashboardData } from '#shared/types/member-dashboard'

const props = defineProps<{ data: MemberDashboardData }>()
const query = ref('')
const filter = ref('All pages')
const categories = [
  { label: 'All pages', icon: 'i-lucide-layout-grid' },
  { label: 'Training', icon: 'i-lucide-calendar-days' },
  { label: 'Membership', icon: 'i-lucide-contact' }
]

const results = computed(() => {
  const { member, sessions, plans } = props.data
  const pages = [
    { category: 'Training', label: 'My schedule', detail: `${sessions.length} upcoming ${sessions.length === 1 ? 'session' : 'sessions'}`, to: '/dashboard#bookings', icon: 'i-lucide-calendar-days', image: '/images/club-bag.webp' },
    { category: 'Membership', label: 'My profile', detail: `${member.tier ?? 'Unranked'} · ${member.points} loyalty points`, to: '/members/' + member.id, icon: 'i-lucide-contact', image: '' },
    { category: 'Membership', label: 'Gate pass', detail: plans.length ? 'Scan to enter or leave your club' : 'QR code · No active plan', to: '/dashboard#gate', icon: 'i-lucide-qr-code', image: '' },
    { category: 'Training', label: 'Training and visit history', detail: 'Past PT sessions and club visits', to: '/dashboard#history', icon: 'i-lucide-history', image: '' },
    { category: 'Membership', label: 'Branches and plans', detail: 'Locations, opening hours and prices', to: '/branches', icon: 'i-lucide-map-pin', image: '/images/club-floor.webp' }
  ]
  return pages.filter(page => (filter.value === 'All pages' || page.category === filter.value)
    && [page.label, page.detail, page.category].join(' ').toLowerCase().includes(query.value.toLowerCase()))
})

async function openFirst() {
  if (results.value[0]) await navigateTo(results.value[0].to)
}

function reset() {
  query.value = ''
  filter.value = 'All pages'
}
</script>
