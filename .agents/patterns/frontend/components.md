# Frontend Component Pattern

- The owning parent component or page handles feature logic, prepares data for display, and calls [Pinia store methods](stores.md) for shared state updates and backend operations.
- Pass prepared data and state down to child components through props. Child components render those props and emit events that describe user actions.
- Handle emitted events in the owning parent or page. For example, a form emits `submit` with the entered values. The page handles the submission, calls the appropriate store method, and passes the resulting state back through props.

## Vue File Order

- In Vue single-file components, place `<template>` before `<script>`.

## Markup

- Do not add `aria-*` attributes to frontend markup.

## Components and Layouts

- Prefer customizing a suitable component already available in the project or Nuxt UI. Use its props, slots, or theme options as appropriate. Build a new component when the available components cannot meet the need.
- Check the [Nuxt UI component catalog](https://ui.nuxt.com/docs/components) before writing markup or layout utilities. Use an existing component when it fits, such as [`UMain`](https://ui.nuxt.com/docs/components/main) for the main content area.
- Put page structure shared across routes in [`app/layouts/`](https://nuxt.com/docs/4.x/directory-structure/app/layouts). Keep page-specific content and behavior in the pages that use the layout.

## When to Extract a Component

- Keep small, readable, one-off markup in the owning page or component.
- Extract a component when the same UI is used in multiple places or when a distinct section has become large enough to make its parent hard to read. For a single-use section, extract it only when the split makes the parent easier to follow.
- Keep single-use variations at their call sites. When a shared component fits, use its props and slots directly. Avoid creating a base component with a separate wrapper for each page when those wrappers are each used only once.

## Component Documentation

When creating or updating a component, add or update its entry in `docs/frontend/components.md`. Use the exact component name as the heading. List its props, slots, and emitted events.

```markdown
## name
props
slots
emit
```

## Allowed Vue APIs

Keep Vue state and lifecycle code beginner-friendly. Use these approved APIs:

- `ref` for state.
- `computed` for derived values.
- `onMounted` for work that runs after mounting.

Do not use `reactive`. If another Vue concept is essential, explain why and obtain explicit user confirmation before using it. Add it to this list after approval.

## Error Feedback

Use Nuxt UI's `useToast()` for error messages. Show the toast from the owning page or parent component that handles the failed action. Do not render inline error text.
