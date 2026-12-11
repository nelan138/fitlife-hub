import type { ClubCatalog } from '#shared/types/catalog'
import type { CatalogInput } from '#shared/catalog-input'

export const useCatalogStore = defineStore('catalog', function () {
  const request = useRequestFetch()

  function read() {
    return request<ClubCatalog>('/api/catalog')
  }

  function save(input: CatalogInput) {
    const { section, ...body } = input
    return request<{ id?: number, name?: string }>('/api/catalog/' + section, { method: 'POST', body })
  }

  return { read, save }
})
