import type { Role } from './auth'

declare module '#auth-utils' {
  interface User {
    profileId: number
    name: string
    role: Role
  }
}
