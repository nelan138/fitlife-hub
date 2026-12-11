<template>
  <main class="mx-auto grid min-h-svh max-w-screen-2xl grid-rows-[auto_1fr] gap-2 bg-default p-4 md:grid-cols-[1.1fr_1fr] md:grid-rows-1 md:p-6">
    <div class="relative isolate flex min-h-[clamp(9rem,22svh,14rem)] flex-col items-start justify-between gap-3 overflow-hidden rounded-3xl bg-ink p-[clamp(1.25rem,4vw,4rem)]">
      <NuxtImg
        src="/images/pt-training.webp"
        alt="An athlete training with battle ropes."
        width="1086"
        height="1448"
        sizes="sm:53vw md:50vw lg:50vw"
        fetchpriority="high"
        class="absolute inset-0 -z-1 size-full object-cover object-center opacity-60"
      />

      <p class="flex items-center gap-2.5 text-[0.8125rem] leading-tight text-white">
        <NuxtImg
          src="/images/hcmus-emblem.png"
          alt=""
          width="211"
          height="182"
          sizes="68px"
          class="h-auto w-[clamp(2.75rem,4.5vw,4.25rem)]"
        />

        <span><strong class="block text-base">HCMUS</strong> Student project</span>
      </p>

      <p class="font-display text-[clamp(3rem,7.5vw,8.5rem)] leading-none font-extrabold tracking-[-0.035em] text-white uppercase italic">
        FitLife <span class="text-lavender">Hub</span>
      </p>
    </div>

    <section
      aria-labelledby="login-title"
      class="grid content-start justify-items-center px-[clamp(1rem,5vw,5rem)] py-[clamp(2rem,6vw,6rem)] md:content-center"
    >
      <div class="w-full max-w-sm">
        <h1
          id="login-title"
          class="font-headline text-[clamp(2.75rem,4.2vw,4.5rem)] leading-[1.05] font-semibold tracking-tight text-highlighted"
        >
          Sign in
        </h1>

        <p class="mt-3 text-base text-muted">
          Use the email linked to your member or staff account.
        </p>

        <form
          aria-labelledby="login-title"
          class="mt-8 space-y-6"
          @submit.prevent="signIn"
        >
          <UFormField
            label="Email address"
            size="lg"
          >
            <UInput
              v-model="email"
              type="email"
              autocomplete="username"
              autocapitalize="none"
              :spellcheck="false"
              placeholder="you@example.com"
              icon="i-lucide-mail"
              size="xl"
              required
              class="w-full"
              :ui="{ base: 'min-h-12 rounded-lg bg-elevated' }"
            />
          </UFormField>

          <UFormField
            label="Password"
            size="lg"
          >
            <UInput
              v-model="password"
              :type="showPassword ? 'text' : 'password'"
              autocomplete="current-password"
              placeholder="Enter your password"
              icon="i-lucide-lock-keyhole"
              size="xl"
              required
              class="w-full"
              :ui="{ base: 'min-h-12 rounded-lg bg-elevated pe-12' }"
            >
              <template #trailing>
                <UButton
                  type="button"
                  variant="ghost"
                  color="neutral"
                  :icon="showPassword ? 'i-lucide-eye-off' : 'i-lucide-eye'"
                  :aria-label="showPassword ? 'Hide password' : 'Show password'"
                  class="size-10 justify-center"
                  @click="showPassword = !showPassword"
                />
              </template>
            </UInput>
          </UFormField>

          <UButton
            :loading="pending"
            type="submit"
            label="Sign in"
            trailing-icon="i-lucide-arrow-right"
            size="xl"
            block
            class="min-h-12 justify-between rounded-full bg-ink px-6 text-white hover:bg-ink/85"
          />

          <p
            v-if="errorMessage"
            role="status"
            class="text-sm text-error"
          >
            {{ errorMessage }}
          </p>
        </form>

        <p class="mt-8 border-t border-default pt-5 text-sm text-muted">
          New member? Register at your club’s reception.
        </p>
      </div>
    </section>
  </main>
</template>

<script setup lang="ts">
useHead({ title: 'Sign in · FitLife Hub', htmlAttrs: { lang: 'en' } })

const email = ref('')
const password = ref('')
const showPassword = ref(false)

const pending = ref(false)
const errorMessage = ref('')

const session = useUserSession()

async function signIn() {
  if (pending.value) return

  pending.value = true
  errorMessage.value = ''

  try {
    await $fetch('/api/auth/login', {
      method: 'POST',
      body: { email: email.value, password: password.value }
    })

    await session.fetch()
    if (!session.user.value) throw new Error('Session unavailable')

    await navigateTo('/dashboard')
  } catch (error) {
    const status = (error as { statusCode?: number }).statusCode
    errorMessage.value = status === 401 ? 'Incorrect email or password.' : 'Unable to sign in. Please try again.'
  } finally {
    pending.value = false
  }
}
</script>
