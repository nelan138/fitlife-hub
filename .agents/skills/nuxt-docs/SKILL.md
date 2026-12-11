---
name: nuxt-docs
description: Consult version-matched official Nuxt documentation when implementing, debugging, or explaining Nuxt framework behavior, including routing, rendering, data fetching, and configuration.
---

# Nuxt documentation

For an existing app, determine the resolved Nuxt version from its installed package or lockfile. For migration work, distinguish the current version from the target version.

Search the [Nuxt documentation index](https://nuxt.com/llms.txt) for the API name, configuration key, or guide topic. Open the matching Markdown page and check its version before applying an example. If the index features a different major, browse the appropriate version under `https://nuxt.com/docs/<version>/`. Append `.md` to a documentation page URL to read it as Markdown.

Use the API reference for signatures and defaults. For behavior spanning server rendering and client hydration, pair the API entry with the relevant rendering or data-fetching guide. Check the project's directory layout and configuration before adopting a guide's file paths.

For module-specific options, follow the module's own documentation. When explaining a framework decision, link the versioned page that supports it.
