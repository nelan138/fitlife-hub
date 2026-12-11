interface EmploymentContact {
  id: number
  name: string
  phone: string
  email: string | null
  active: boolean
  jobTitle: string
}

export interface EmploymentFormData {
  employee: EmploymentContact | null
  branches: { id: number, name: string }[]
}
