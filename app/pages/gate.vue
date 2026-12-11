<template>
  <MemberPortal
    v-slot="{ data }"
    title="Gate pass"
  >
    <section class="grid gap-6 rounded-3xl bg-ink text-white md:grid-cols-[1.15fr_1fr]">
      <div class="flex flex-col items-start justify-center gap-5 px-6 pt-8 md:p-12">
        <UIcon
          name="i-lucide-scan-line"
          class="size-10 text-lavender"
        />

        <h2 class="font-headline text-4xl leading-tight font-semibold lg:text-6xl">
          Scan at the gate
        </h2>

        <p class="max-w-sm text-base">
          Present this code at the branch scanner when entering or leaving.
        </p>
      </div>

      <div class="grid justify-items-center gap-3 m-4 mt-0 rounded-2xl bg-white px-5 py-6 text-ink md:m-6 md:py-10">
        <img
          :src="qrImage(data.member.id)"
          width="240"
          height="240"
          class="w-full max-w-60 rounded-lg border-4 border-lavender"
          alt="Member ID QR code"
        >

        <p class="text-center font-medium">
          {{ data.member.name }} · Member ID {{ data.member.id }}
        </p>
      </div>
    </section>
  </MemberPortal>
</template>

<script setup lang="ts">
import { renderSVG } from 'uqr'

function qrImage(memberId: number) {
  return 'data:image/svg+xml,' + encodeURIComponent(renderSVG(String(memberId), { border: 4 }))
}
</script>
