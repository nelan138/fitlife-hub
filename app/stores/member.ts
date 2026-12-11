import type { MemberLookupQuery, MemberLookupResult, MemberProfile, MemberProfileInput } from '#shared/types/member'

export const useMemberStore = defineStore('member', function () {
  const request = useRequestFetch()

  function lookup(query: MemberLookupQuery) {
    return request<MemberLookupResult[]>('/api/members', { query })
  }

  function profile(id: number) {
    return request<MemberProfile>('/api/members/' + id)
  }

  function register(input: MemberProfileInput) {
    return request<MemberProfile>('/api/members', { method: 'POST', body: input })
  }

  function update(id: number, input: MemberProfileInput) {
    return request<MemberProfile>('/api/members/' + id, { method: 'PUT', body: input })
  }

  return { lookup, profile, register, update }
})
