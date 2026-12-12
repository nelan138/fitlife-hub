export {}

declare module '#app' {
  interface PageMeta {
    roles?: Role[]
    ownProfileRoles?: Role[]
    staffLink?: { label: string, icon: string }
  }
}
