# FitLife Hub code conventions

## Vue components

- Put `<template>` first, followed by `<script setup lang="ts">`, then `<style>` when needed.
- Leave a blank line between sibling elements, including Vue components.
- Use double quotes around template attributes and single quotes for strings inside expressions.
- Group related declarations together. Leave a blank line between imports, state, and functions.
- Use `UAuthForm` for sign-in, `UNavigationMenu` for navigation and `USelectMenu` when a user must choose a search result. Let these components handle password visibility, loading and keyboard interaction.

```vue
<template>
  <main>
    <h1>Dashboard</h1>

    <NuxtLink to="/dashboard#bookings">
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

Use the 16 tables in the [physical design, §3.3.2](../context/incomplete_project_rp.md#3.3.2-chuyển-đổi-lược-đồ-quan-hệ-thành-bảng) for `server/sql/create-tables.sql`. Keep website-specific additions such as sign-in accounts and per-branch prices in `server/sql/app-support.sql`.

The report lists `HoaDon.MaHV`, `MaNV` and `MaCN` as `CHAR`. Use `INT` for these foreign keys to match the primary keys of `HoiVien`, `NhanVien` and `ChiNhanh`.

Store each procedure in `server/sql/procedures/<feature>/<ProcedureName>.sql`. Use `CREATE OR ALTER PROCEDURE`, followed by `GO`. Put its `GRANT EXECUTE` in the same file when the app calls it directly. For example, member lookup lives in [SearchMembers.sql](../../server/sql/procedures/members/SearchMembers.sql).

`scripts/local.sh` and the workflow tests use `scripts/schema.sh` to load tables, upgrades, website-specific objects, shared functions/views/triggers, procedures and then sample data. The launcher discovers the feature files on every start. List a procedure in `prerequisites` when another procedure calls it.

## Checking formatting

Run `npm run lint` from the project root to check the code. Run `npm run lint -- --fix` to apply automatic fixes. If saving a Vue file reintroduces errors, configure the editor to use ESLint for Vue formatting.
