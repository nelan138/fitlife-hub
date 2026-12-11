import type { Role } from '../access'

declare module '#auth-utils' {
  interface User {
    role: Role
    profileId: number
    name: string
  }
}
