<template>
  <section
    class="portal-feature"
    aria-label="Training and membership"
  >
    <div class="flex flex-col items-start gap-6">
      <div
        v-if="!schedule"
        class="portal-switch"
        aria-label="Overview options"
        role="group"
      >
        <button
          v-for="tab in tabs"
          :key="tab"
          :aria-pressed="active === tab"
          type="button"
          @click="active = tab"
        >
          {{ tab }}
        </button>
      </div>

      <h2 class="font-headline text-[clamp(2rem,3.65vw,3.5rem)] leading-[1.15] font-semibold tracking-tight text-balance">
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
        :to="active === 'Membership' ? '/members/' + data.member.id : schedule ? '#history' : '/bookings'"
        :label="active === 'Membership' ? 'Open my profile' : schedule ? 'View session history' : 'View my schedule'"
        :icon="active === 'Membership' ? 'i-lucide-user-round' : 'i-lucide-calendar-days'"
        class="min-h-12 justify-center rounded-full bg-ink px-6 font-semibold text-white hover:bg-ink/85"
      />
    </div>

    <NuxtImg
      :src="active === 'Membership' ? '/images/club-floor.webp' : '/images/pt-training.webp'"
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
import type { MemberDashboardData } from '#shared/types/member-dashboard'

const props = defineProps<{ data: MemberDashboardData, schedule?: boolean }>()
const tabs = ['Training', 'Membership'] as const
const active = ref<typeof tabs[number]>('Training')
const next = computed(() => props.data.sessions[0])

const memberIcons = ['i-lucide-user-round', 'i-lucide-ticket', 'i-lucide-award']
const trainingIcons = computed(() => next.value
  ? ['i-lucide-user-round', 'i-lucide-map-pin']
  : ['i-lucide-calendar-days', 'i-lucide-message-circle'])

const details = computed(() => {
  const { member, plans } = props.data
  if (active.value === 'Membership') {
    return [member.name, plans[0]?.name ?? 'No active plan on record', `${member.tier ?? 'Unranked'} · ${member.points} loyalty points`]
  }
  if (next.value) return [next.value.trainer, next.value.branch]
  return ['No upcoming PT sessions', 'Contact reception to book or change a session.']
})
</script>
