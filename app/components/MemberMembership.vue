<template>
  <section class="grid gap-6 sm:grid-cols-[1.15fr_1fr]">
    <div class="relative isolate overflow-hidden rounded-3xl bg-blush p-6 text-ink sm:p-10 space-y-6">
      <h2 class="flex items-center gap-2 font-medium">
        <UIcon
          name="i-lucide-contact"
          class="size-5 text-ink/75"
        />

        My membership
      </h2>

      <div>
        <p class="font-headline text-5xl font-semibold wrap-break-word text-ink">
          {{ data.member.name }}
        </p>

        <p
          v-for="plan in data.plans"
          :key="plan.name + plan.expires"
          class="mt-1"
        >
          {{ plan.name }} · Expires {{ plan.expires }}
        </p>

        <p
          v-if="!data.plans.length"
          class="mt-1 text-ink/75"
        >
          No active plan on record
        </p>
      </div>

      <dl class="grid grid-cols-2 gap-4 border-t border-ink/15 pt-4">
        <div>
          <dt class="text-sm text-ink/75">
            Membership tier
          </dt>

          <dd class="mt-1 text-xl font-bold">
            {{ data.member.tier ?? 'Unranked' }}
          </dd>
        </div>

        <div>
          <dt class="text-sm text-ink/75">
            Loyalty points
          </dt>

          <dd class="mt-1 text-xl font-bold">
            {{ data.member.points }}
          </dd>
        </div>
      </dl>
    </div>

    <section class="py-4 sm:px-6">
      <h3 class="font-headline text-3xl font-semibold">
        Personal details
      </h3>

      <dl class="mt-5 grid grid-cols-[auto_1fr] gap-x-5 gap-y-4 border-t border-default pt-5">
        <dt>Email</dt>

        <dd class="wrap-anywhere">
          {{ data.member.email ?? 'No email on file' }}
        </dd>

        <dt>Phone</dt>

        <dd>{{ data.member.phone }}</dd>

        <dt>Date of birth</dt>

        <dd>{{ data.member.birthDate }}</dd>

        <dt>National ID</dt>

        <dd>{{ data.member.nationalId }}</dd>

        <dt>Gender</dt>

        <dd>{{ ({ Nam: 'Male', Nữ: 'Female', Khác: 'Other' } as Record<string, string>)[data.member.gender] ?? data.member.gender }}</dd>

        <dt>12-month spend</dt>

        <dd>{{ commerceMoney(data.member.spend) }}</dd>

        <dt>Joined</dt>

        <dd>{{ data.member.joined }}</dd>
      </dl>
    </section>
  </section>
</template>

<script setup lang="ts">
import type { MemberDashboardData } from '#shared/types/member-dashboard'
import { commerceMoney } from '~/utils/commerce'

defineProps<{ data: MemberDashboardData }>()
</script>
