import type { z } from 'zod'
import type { catalogInput } from '../catalog-input'

export type ClubCatalog = {
  branches: { id: number, name: string, address: string, phone: string, opens: string, closes: string, capacity: number }[]
  services: { id: number, name: string }[]
  plans: { id: number, name: string, branchId: number, serviceId: number, months: number, price: number, sessions: number | null, purchased: boolean }[]
  products: { id: number, name: string, category: string, price: number }[]
  tiers: { name: string, threshold: number }[]
}

export type CatalogInput = z.input<typeof catalogInput>

export type CatalogSection = CatalogInput['section']

export type CatalogSaveResult
  = | { id: number, name?: never }
    | { name: string, id?: never }
