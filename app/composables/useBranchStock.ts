export function useBranchStock() {
  const store = useCommerceStore()

  async function products(branchId: number): Promise<CommerceItem[]> {
    const rows = await store.products(branchId, { keyword: '' })

    return rows.map(function (row) {
      return {
        id: row.MaSP,
        name: row.TenSP,
        category: row.LoaiSP,
        price: row.GiaBan,
        stock: row.SoLuongTon,
        stocked: true
      }
    })
  }

  async function inventory(branchId: number, includeUnstocked: boolean): Promise<CommerceItem[]> {
    const [rows, catalog] = await Promise.all([store.inventory(branchId), store.catalog()])
    const quantities = new Map<number, number>()

    for (const row of rows) quantities.set(row.MaSP, row.SoLuongTon)

    const items = []

    for (const item of catalog) {
      const stocked = quantities.has(item.id)
      if (!includeUnstocked && !stocked) continue

      items.push({ ...item, stocked, stock: quantities.get(item.id) ?? 0 })
    }

    return items
  }

  return { products, inventory }
}
