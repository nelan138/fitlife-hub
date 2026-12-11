# FitLife Hub

Start the Nuxt UI app locally with pnpm.

```bash
pnpm install
pnpm dev
```

For production, set `NUXT_APP_SECRET` in the server environment so Auth Utils
can seal session cookies. Generate a value with `openssl rand -hex 32` and
keep it stable across deployments. Nuxt supplies a secret during development.
