export type CommerceKind = 'plan' | 'retail'
export type PaymentMethod = 'cash' | 'card' | 'vnpay'

export interface CommerceItem {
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

export interface CommerceCatalog {
  branch: { id: number, name: string, today: string }
  items: CommerceItem[]
}

export interface CommerceInvoiceSummary {
  id: number
  issued: string
  memberName: string
  staffName: string
  payment: string
  total: number
}

export interface CommerceReceipt extends CommerceInvoiceSummary {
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

export interface CommerceCheckoutRequest {
  kind: CommerceKind
  memberId: number
  payment: PaymentMethod
  discount: number
  requestId: string
  lines: { id: number, quantity: number, starts: string | null, quotedPrice: number }[]
}
