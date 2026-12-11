import type { MemberLookupQuery, MemberLookupResult } from '#shared/types/member'

export const useMemberStore = defineStore('member', function () {
  const request = useRequestFetch()

  function lookup(query: MemberLookupQuery) {
    return request<MemberLookupResult[]>('/api/members', { query })
  }

  return { lookup }
})
