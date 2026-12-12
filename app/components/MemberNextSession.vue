<template>
  <section class="portal-feature">
    <div class="flex flex-col items-start gap-6">
      <fieldset class="portal-switch">
        <legend class="sr-only">
          Overview options
        </legend>

        <label
          v-for="tab in tabs"
          :key="tab"
          class="inline-flex min-h-11 cursor-pointer items-center rounded-full px-4 has-checked:bg-default has-checked:ring has-checked:ring-default has-focus-visible:outline-2"
        >
          <input
            v-model="active"
            type="radio"
            name="overview"
            :value="tab"
            class="sr-only"
          >

          {{ tab }}
        </label>
      </fieldset>

      <h2 class="font-headline text-[clamp(2rem,3.65vw,3rem)] leading-tight font-semibold tracking-tight text-balance">
        <template v-if="active === 'Membership'">
          Your membership at <span class="portal-accent">FitLife Hub</span>
        </template>

        <template v-else-if="next">
          {{ next.starts.slice(0, 10) }}<br>

          <span class="portal-accent">PT at {{ next.starts.slice(11) }}</span>
        </template>

        <template v-else>
          Plan your next <span class="portal-accent">PT session</span>
        </template>
      </h2>

      <ul class="space-y-3">
        <li
          v-for="(line, index) in details"
          :key="line"
          class="flex items-center gap-3"
        >
          <UIcon
            :name="active === 'Membership' ? memberIcons[index] : trainingIcons[index]"
            class="size-5 shrink-0 text-rose-accent"
          />

          {{ line }}
        </li>
      </ul>

      <UButton
        :to="active === 'Membership' ? profilePath : '/dashboard#bookings'"
        :label="active === 'Membership' ? 'Open my profile' : next ? 'View my bookings' : 'Book a PT session'"
        :icon="active === 'Membership' ? 'i-lucide-user-round' : 'i-lucide-calendar-days'"
        class="min-h-12 justify-center rounded-full bg-ink px-6 font-semibold text-white hover:bg-ink/85"
      />
    </div>

    <NuxtImg
      :src="active === 'Membership' ? '/images/club-floor.webp' : '/images/club-bag.webp'"
      alt=""
      width="1280"
      height="880"
      sizes="md:47vw xl:680px"
      fetchpriority="high"
      class="hidden aspect-[1.43] w-full rounded-3xl object-cover md:block"
    />
  </section>
</template>

<script setup lang="ts">
import type { UpcomingBooking } from '#shared/types/training'

const props = defineProps<{ next?: UpcomingBooking, membershipDetails: string[], profilePath: string }>()
const tabs = ['Training', 'Membership'] as const
const active = ref<typeof tabs[number]>('Training')

const memberIcons = ['i-lucide-user-round', 'i-lucide-ticket', 'i-lucide-award']

const trainingIcons = computed(function () {
  return props.next
    ? ['i-lucide-user-round', 'i-lucide-map-pin']
    : ['i-lucide-calendar-days', 'i-lucide-clock']
})

const details = computed(function () {
  if (active.value === 'Membership') return props.membershipDetails
  if (props.next) return [props.next.trainer, props.next.branch]
  return ['No upcoming PT sessions', 'Choose a branch and an available hour below.']
})
</script>
