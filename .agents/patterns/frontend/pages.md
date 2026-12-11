# Frontend Page Pattern

## Page Composition

- Give similar pages a consistent layout and place their main components in predictable locations.
- Reuse a layout in `app/layouts/` when routes share a page shell. Reuse shared headers and sidebars where they serve the same purpose across pages.
- When multiple pages render content in the same section pattern, reuse a shared `Section` component. Pass common values such as titles through props and use slots for page-specific content. Check for a suitable [existing component](components.md#components-and-layouts) before creating one.

## When to Add a Route

- Give an independent workflow or a screen with its own page-level access requirements one canonical route. Group related destinations by feature, such as `/members` and `/members/:id`.
- Keep related content in sections when it supports the same task. Use an anchor for a section that needs a direct link, such as `/dashboard#gate`. Promote the section to its own route when it becomes an independent destination, such as a dedicated gate kiosk.
- Use query parameters for shareable filters on the same page. Use `v-if` for role-specific controls within a shared workflow and follow the [route access rules](#route-access) for whole-page access.

## Route Access

- Authenticate the user and check access to protected pages in Nuxt route middleware under `app/middleware/`.
- Declare route access requirements in the page's `definePageMeta()`, including the middleware and any allowed roles. The middleware reads the target route's metadata to decide whether navigation can proceed.

## Authentication and Landing

- Use the existing `nuxt-auth-utils` module for session management. The backend checks credentials and creates the session after a successful sign-in.
- Send every role to `/` after sign-in. Route middleware reads the session and sends the user to the appropriate page for their role. Middleware directs users without a session to sign-in.

## Loading States

Choose the loading treatment that fits the screen. Use a skeleton when the content layout is known, or a page-level loading indicator when the whole screen is waiting.

## Form Validation

Validate input at the form. Define the rules inside the form or pass them through props when the owning page or parent provides them. Child forms emit valid values, and the owner handles submission through the appropriate store action. Follow the [error feedback rule](components.md#error-feedback).
