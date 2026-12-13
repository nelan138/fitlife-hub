export const useCommerceStore = defineStore('commerce', function () {
  const request = useRequestFetch()

  function plans(branchId: number, memberId?: number) {
    const query: PlanQuery = { memberId }

    return request<CommerceItem[]>('/api/branches/' + branchId + '/plans', { query })
  }

  function products(branchId: number, query: ProductQuery) {
    return request<BranchProduct[]>('/api/branches/' + branchId + '/products', { query })
  }

  function inventory(branchId: number) {
    return request<StockItem[]>('/api/branches/' + branchId + '/inventory')
  }

  function catalog() {
    return request<CommerceItem[]>('/api/products')
  }

  async function adjust(branchId: number, productId: number, quantity: number) {
    const body: StockAdjustment = { quantity }

    await request('/api/branches/' + branchId + '/products/' + productId + '/adjustments', { method: 'POST', body })
  }

  function create(body: InvoiceRequest) {
    return request<CreatedInvoice>('/api/invoices', { method: 'POST', body })
  }

  function invoices(page: number, kind?: CommerceKind, q?: string) {
    const query: InvoiceQuery = { page, kind, q }

    return request<InvoicePage>('/api/invoices', { query })
  }

  function receipt(id: number) {
    return request<CommerceReceipt>('/api/invoices/' + id)
  }

  return { plans, products, inventory, catalog, adjust, create, invoices, receipt }
})
