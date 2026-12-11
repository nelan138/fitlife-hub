interface MemberContact {
  name: string
  phone: string
  nationalId: string
  email: string | null
  gender: string
  birthDate: string
}

export interface ReceptionRecord {
  member: MemberContact & {
    id: number
    hasAccount: boolean
    joined: string
    tier: string | null
    points: number
    spend: number
  }
  plans: { name: string, branch: string, starts: string, expires: string }[]
}

export interface MemberMatch {
  id: number
  name: string
  phone: string
}
