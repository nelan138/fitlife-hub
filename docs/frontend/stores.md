## useAuthStore

states: The session belongs to Nuxt Auth Utils.

methods:

1. `signIn(credentials: LoginRequest): Promise<void>` submits the credentials and refreshes the session.
2. `signOut(): Promise<void>` clears the session and cached page data.

## useMemberStore

states: None. Each lookup screen owns its result.

methods:

1. `lookup(query: MemberLookupQuery): Promise<MemberLookupResult[]>` searches by one member ID, phone number, or citizen ID.
2. `profile(id: number): Promise<MemberProfile>` loads the reception profile for editing.
3. `register(input: MemberProfileInput): Promise<MemberProfile>` registers a member.
4. `update(id: number, input: MemberProfileInput): Promise<MemberProfile>` saves the member’s profile.
