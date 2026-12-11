import type { BranchProduct, CreatedInvoice, InvoiceRequest, StockItem } from '#shared/types/club'
import type { CommerceItem, CommerceKind, CommerceReceipt, InvoicePage } from '#shared/types/commerce'

export const useCommerceStore = defineStore('commerce', function () {
  const request = useRequestFetch()

  function plans(branchId: number, memberId?: number) {
    return request<CommerceItem[]>('/api/branches/' + branchId + '/plans', { query: { memberId } })
  }

  async function products(branchId: number) {
    const rows = await request<BranchProduct[]>('/api/branches/' + branchId + '/products', { query: { keyword: '' } })
    return rows.map(row => ({ id: row.MaSP, name: row.TenSP, category: row.LoaiSP, price: row.GiaBan, stock: row.SoLuongTon, stocked: true }))
  }

  async function inventory(branchId: number, includeUnstocked: boolean) {
    const [rows, directory] = await Promise.all([
      request<StockItem[]>('/api/branches/' + branchId + '/inventory'),
      request<CommerceItem[]>('/api/products')
    ])
    const stocks = new Map(rows.map(row => [row.MaSP, row.SoLuongTon]))
    return directory.filter(item => includeUnstocked || stocks.has(item.id))
      .map(item => ({ ...item, stocked: stocks.has(item.id), stock: stocks.get(item.id) ?? 0 }))
  }

  function adjust(branchId: number, productId: number, quantity: number) {
    return request('/api/branches/' + branchId + '/products/' + productId + '/adjustments', { method: 'POST', body: { quantity } })
  }

  function create(body: InvoiceRequest) {
    return request<CreatedInvoice>('/api/invoices', { method: 'POST', body })
  }

  function invoices(page: number, kind?: CommerceKind, q?: string) {
    return request<InvoicePage>('/api/invoices', { query: { page, kind, q } })
  }

  function receipt(id: number) {
    return request<CommerceReceipt>('/api/invoices/' + id)
  }

  return { plans, products, inventory, adjust, create, invoices, receipt }
})
