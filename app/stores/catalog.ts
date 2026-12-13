export const useCatalogStore = defineStore('catalog', function () {
  const request = useRequestFetch()

  function read() {
    return request<ClubCatalog>('/api/catalog')
  }

  function save(input: CatalogInput) {
    const { section, ...body } = input

    return request<CatalogSaveResult>('/api/catalog/' + section, { method: 'POST', body })
  }

  return { read, save }
})
