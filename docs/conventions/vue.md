# FitLife Hub code conventions

## Vue components

- Put `<template>` first, followed by `<script setup lang="ts">`, then `<style>` when needed.
- Leave a blank line between sibling elements, including Vue components.
- Use double quotes around template attributes and single quotes for strings inside expressions.
- Group related declarations together. Leave a blank line between imports, state, and functions.

```vue
<template>
  <main>
    <h1>Dashboard</h1>

    <NuxtLink to="/bookings">
      {{ linkLabel }}
    </NuxtLink>
  </main>
</template>

<script setup lang="ts">
const linkLabel = 'Bookings'
</script>
```

## JavaScript and TypeScript

Use single quotes for strings. Omit trailing commas and statement-ending semicolons. Keep `else`, `catch`, and `finally` on the same line as the preceding closing brace.

## SQL setup

Keep database setup, schema, and seed SQL in `server/sql/`. Run the files from `scripts/local.sh` in dependency order. The launcher runs on every local startup, so scripts must handle existing tables and sample accounts.

## Checking formatting

Run `npm run lint` from the project root to check the code. Run `npm run lint -- --fix` to apply automatic fixes. If saving a Vue file reintroduces errors, configure the editor to use ESLint for Vue formatting.
