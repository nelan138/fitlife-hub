<template>
  <UMain class="grid min-h-svh grid-rows-[1fr_auto] bg-default md:grid-cols-[53%_47%] md:grid-rows-1">
    <div class="flex min-w-0 flex-col px-6 py-6 sm:px-10 md:px-[5vw] md:py-10">
      <header class="flex flex-wrap items-center gap-x-4 gap-y-1">
        <p class="font-display text-3xl font-extrabold text-highlighted uppercase italic">
          FitLife <span class="text-primary">Hub</span>
        </p>

        <p class="text-xs text-muted">
          HCMUS student project
        </p>
      </header>

      <UAuthForm
        title="Sign in"
        description="Use the email linked to your member or staff account."
        autocapitalize="none"
        :spellcheck="false"
        :as="{ title: 'h1' }"
        :fields="fields"
        :schema="loginSchema"
        :submit="{ label: 'Sign in', trailingIcon: 'i-lucide-arrow-right', color: 'neutral', size: 'xl', class: 'min-h-12 justify-between rounded-full px-6' }"
        loading-auto
        class="m-auto max-w-md space-y-8 py-10"
        :ui="{
          header: 'text-left md:text-center',
          title: 'font-headline text-4xl md:text-5xl leading-[1.05] tracking-tight',
          description: 'mt-3'
        }"
        @error="showValidationError"
        @submit="signIn"
      />
    </div>

    <aside
      class="grid min-h-48 place-items-center rounded-t-[3rem] bg-blush md:rounded-t-none md:rounded-l-[5rem] px-6 pt-12 pb-8 text-center md:py-12 md:ps-[6vw] md:pe-[3vw]"
    >
      <div class="space-y-4">
        <h2
          class="font-headline text-3xl leading-[1.05] font-semibold tracking-tight text-highlighted md:text-[clamp(3rem,4.8vw,5rem)]"
        >
          Welcome <span class="md:block">back!</span>
        </h2>

        <p class="mx-auto max-w-[28ch] text-base text-muted">
          New member? Register at your club’s reception.
        </p>
      </div>
    </aside>
  </UMain>
</template>

<script setup lang="ts">
import type { AuthFormField, FormErrorEvent, FormSubmitEvent } from '@nuxt/ui'
import { loginSchema, type LoginRequest } from '#shared/types/auth'

definePageMeta({ middleware: 'authorization' })
useHead({ title: 'Sign in · FitLife Hub', htmlAttrs: { lang: 'en' } })

const fields: AuthFormField[] = [
  {
    name: 'email',
    label: 'Email address',
    type: 'email',
    autocomplete: 'username',
    placeholder: 'you@example.com',
    icon: 'i-lucide-mail',
    size: 'xl',
    variant: 'subtle',
    error: false,
    required: true
  },
  {
    name: 'password',
    label: 'Password',
    type: 'password',
    autocomplete: 'current-password',
    placeholder: 'Enter your password',
    icon: 'i-lucide-lock-keyhole',
    size: 'xl',
    variant: 'subtle',
    error: false,
    required: true
  }
]

const auth = useAuthStore()
const toast = useToast()

function showValidationError(event: FormErrorEvent) {
  const error = event.errors[0]
  if (!error) return

  toast.add({ title: error.message, color: 'error' })
  if (error.id) document.getElementById(error.id)?.focus()
}

async function signIn({ data }: FormSubmitEvent<LoginRequest>) {
  try {
    await auth.signIn(data)
    await navigateTo('/', { replace: true })
  } catch (error) {
    const status = (error as { statusCode?: number }).statusCode
    const title = status === 401 ? 'Incorrect email or password.' : 'Unable to sign in. Please try again.'
    toast.add({ title, color: 'error' })
  }
}
</script>

<style scoped>
aside {
  clip-path: ellipse(115% 100% at 65% 100%);
}

@media (min-width: 48rem) {
  aside {
    clip-path: ellipse(100% 67% at 100% 50%);
  }
}
</style>
