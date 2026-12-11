## useAuthStore

states: The session belongs to Nuxt Auth Utils.

methods:

1. `signIn(credentials: LoginRequest): Promise<void>` submits the credentials and refreshes the session.
2. `signOut(): Promise<void>` clears the session and cached page data.
