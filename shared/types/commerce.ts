export type CommerceKind = 'plan' | 'retail'

export type PaymentMethod = 'cash' | 'card' | 'vnpay'

export type PlanQuery = { memberId?: number }

export type InvoiceQuery = { page?: number, kind?: CommerceKind, q?: string }

export type CommerceItem = {
  id: number
  name: string
  category: string
  price: number
  months?: number
  sessions?: number | null
  renewFrom?: string | null
  stock?: number
  stocked?: boolean
}

export type CommerceCatalog = {
  branch: { id: number, name: string, today: string }
  items: CommerceItem[]
}

export type CommerceInvoiceSummary = {
  id: number
  issued: string
  memberName: string
  staffName: string
  payment: string
  total: number
}

export type CommerceReceipt = CommerceInvoiceSummary & {
  kind: CommerceKind
  branch: string
  memberId: number
  discount: number
  subtotal: number
  points: number
  lines: {
    id: number
    name: string
    quantity: number
    price: number
    amount: number
    starts?: string
    expires?: string
  }[]
}

export type InvoicePage = { items: (CommerceInvoiceSummary & { kind: CommerceKind, branch: string })[], hasMore: boolean }
