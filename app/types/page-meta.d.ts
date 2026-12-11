import type { Role } from '#shared/types/auth'

declare module '#app' {
  interface PageMeta {
    roles?: Role[]
    ownProfileRoles?: Role[]
    staffLink?: { label: string, icon: string }
  }
}
