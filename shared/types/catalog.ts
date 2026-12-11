export interface ClubCatalog {
  branches: { id: number, name: string, address: string, phone: string, opens: string, closes: string, capacity: number }[]
  services: { id: number, name: string }[]
  plans: { id: number, name: string, branchId: number, serviceId: number, months: number, price: number, sessions: number | null, purchased: boolean }[]
  products: { id: number, name: string, category: string, price: number }[]
  prices: { branchId: number, productId: number, price: number }[]
  tiers: { name: string, threshold: number }[]
}

export type CatalogSection = 'branches' | 'services' | 'plans' | 'products' | 'tiers'
