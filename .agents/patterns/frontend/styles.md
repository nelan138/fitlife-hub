# FitLife Hub Style Guide

Use a white canvas, deep ink headings, generous separation between sections, and one visually dominant action for the current task. FitLife uses Dribbble’s hierarchy, shared controls, and card rhythm as design references. Keep FitLife branding, language, and gym workflows recognizable. [Dribbble style reference](../../context/dribbble-style.md)

## Theme and implementation

- Reuse the semantic colors and font families in the [project theme](../../../app/assets/css/main.css). Use role-based utilities such as `bg-default`, `bg-elevated`, `text-highlighted`, `text-muted`, and `border-default` for common surfaces and text. Use the FitLife accent tokens where this guide calls for them.
- Start with an existing project or Nuxt UI component. Choose its `size`, `color`, and `variant` props before adjusting slots. Set defaults shared across the app in [`app/app.config.ts`](../../../app/app.config.ts). Use `class` for a local root adjustment and `ui` for a local slot adjustment. [Component pattern](components.md#components-and-layouts) · [Nuxt UI theming](https://ui.nuxt.com/docs/getting-started/theme/components)
- Keep one-off layout classes in the page or layout that owns them. Use the same theme values across pages for repeated visual decisions. Follow the [page composition pattern](pages.md#page-composition) for layout and section reuse.

## Visual foundations

### Typography

Use Mona Sans Expanded Semibold through `font-headline` for headings, Inter through `font-sans` for reading and controls, and Barlow Condensed through `font-display` for the wordmark. The existing theme provides fallbacks. Use sentence case for headings, labels, and actions. Allow headings, member names, and branch names to wrap. Use a single-line ellipsis for secondary captions where the full value is available in the detail view.

| Role | Starting size and line height |
| --- | --- |
| Featured heading | 32/40 px on mobile, up to 48/60 px on a wide screen. Use it for the main overview feature or sign-in heading. |
| Page title | 30/36 px in the page heading area. |
| Section title | 24/32 px for prominent sections and 20/28 px for compact panels. |
| Body and inputs | 16/24 px. Keep body weight regular and use semibold for the key value or action in a group. |
| Control and table text | 14/20 px for buttons, labels, and table cells. |
| Caption and column heading | 12/16 px for supporting metadata and table headings. |

Use tight tracking only on large headings. Check Vietnamese diacritics and long names at narrow widths before adjusting line height. Retain a larger kiosk heading when it needs to be read at a distance, starting at 64 px for the gate prompt.

### Color and surfaces

| Purpose | FitLife treatment |
| --- | --- |
| Page and reading surfaces | White canvas with deep ink `#0D0C22` headings. Use a muted text role for supporting copy and a neutral elevated surface for controls or subtle grouping. |
| Primary action | Ink pill with white text for the main action. Use a quieter neutral outline, ghost button, or link for secondary actions according to emphasis. |
| Brand and selection | Use violet `#5831F1` for interactive accents and focus. Use blush `#FBF2F8` for selected navigation or membership highlights. Save rose accents for brief editorial emphasis. |
| Gate | Use an ink navy `#0F142B` canvas, white instruction, and pale lavender `#D9DFF4` for the scan target. Treat the gate as a distinct inverse surface. |
| Status | Use the Nuxt UI semantic success, warning, error, and info colors. Pair each state with a text label or message and use an icon when it helps recognition. |

Use flat surfaces for the main workspace and reserve decorative gradients for branded elements such as membership art. Use a single 1 px neutral border on panels and a muted 1 px divider between table rows when separation is needed. Reserve soft shadows for menus, overlays, or an interactive card that needs visible elevation. Let Nuxt UI manage overlay stacking above sticky navigation and use its backdrop for blocking dialogs.

### Spacing, sizing, and shape

| Pattern | FitLife default |
| --- | --- |
| Internal spacing | Use 4–8 px between closely related elements, 12–16 px between controls, and 24 px between content groups. Use 40–64 px between major overview sections. |
| Containers | Start with 16 px page gutters on phones, 32 px from `sm` where the layout has space, and 40 px or the existing portal gutter on wide screens. Align sections to the shared layout’s edges. |
| Panels | Start at 20 px padding on narrow screens and 28 px where space allows. Use the existing `rounded-3xl` panel radius (24 px) and `rounded-xl` media radius (12 px) where applicable. |
| Controls | Use a 44 px baseline for buttons and inputs, with 48 px for prominent actions. Use a 24–32 px visual height for chips or badges, with more space around interactive controls on touch screens. Pill rounding identifies standalone actions and chips. Use `rounded-xl` for text fields and circular treatment for avatars. |
| Icons and imagery | Use the project’s Lucide icons, sized 16 px inline, 20 px in controls, or 24 px for standalone actions. Use FitLife or intentionally sourced imagery. Keep preview frames the same ratio within a grid, normally 4:3, with a neutral fallback and centered crop. |

Choose imagery with a soft, feel-good mood and a slightly cute touch. Keep depictions of people exercising simple and understated. A pastel gym bag with a rolled towel can suggest training without showing a workout in detail.

## Page composition and responsive behavior

- Share the header, main content area, sidebar, and section structure across similar routes. Reuse `UHeader`, `UMain`, `UContainer`, and existing layouts where they fit. Give each page a predictable title, optional supporting text, primary action, and content order. Keep navigation close to the wordmark and account controls at the opposite end of the header. Put page-specific filters next to the results they affect.
- Group member destinations in a searchable gallery. Use one column on phones, two at tablet widths, and four where the desktop layout supports them. Keep captions and destination links below each preview. Let real content wrap or stack on narrower screens. Collapse staff navigation into a labelled menu below the desktop sidebar breakpoint and let wide tables scroll inside their own container.
- Keep navigation and filters recognizable at each width. Show the current destination or selected filter with a surface and text treatment. Use a dropdown for short choices and a drawer or dialog when several fields need room. Keep the action to apply filters in the same place across similar views.

## Components, states, and data

| Pattern | FitLife treatment |
| --- | --- |
| Buttons and navigation | Reserve filled emphasis for the primary task and use the error color for destructive actions. Preserve the component’s hover, focus, and pressed styles. Use its loading state to preserve button size during a request. Disabled controls should look inactive. |
| Forms | Keep labels above fields and use consistent field heights. Stack fields on narrow screens and group related inputs when there is room. Keep submit and cancel together. Follow the [form validation](pages.md#form-validation) and [error feedback](components.md#error-feedback) patterns. |
| Cards and lists | Keep the same reading order across repeated items. Lead with the title or key value, place short metadata beside or beneath it, and keep actions in predictable locations. Keep controls available on touch screens when there is no hover. |
| Loading and empty states | Choose a skeleton when the content layout is known. Use a page-level indicator when the whole page is waiting. Put an empty message in the affected region and offer the relevant next action, such as clearing filters. Show failed actions with `useToast()`. |
| Tables and reports | Use quiet row dividers, left-aligned labels, and right-aligned tabular figures for comparable counts and amounts. Reuse the existing date and VND formatters. Use a dash for missing optional values and `0` for a measured zero. Identify chart units and series in labels or a legend when charts are needed. |
| Menus, dialogs, and drawers | Use a menu for a short action list, a dialog for focused confirmation, and a drawer for longer controls on a small screen. Use the chosen component’s existing focus, dismissal, and overlay behavior. |

## Apply it to FitLife screens

- **Sign-in.** Center the form on the left and place registration guidance in a curved welcome panel on the right. Below 48rem, stack the form above the panel.
- **Member overview.** Give the next PT session the most space. Keep the time, trainer, branch, and schedule action together. Training and Membership change the headline, details, photograph, and destination together. Keep the slim blush membership-status band. On phones, collapse header links into a menu and omit the large feature photograph. Order recent activity as session or visit, then trainer or branch, then date and time.
- **Gate.** Put the branch, gate name, scan icon, and prompt in that reading order. Place the card or QR instruction directly below. On success, show whether entry or exit was recorded. On denial, use `useToast()` for the reason and next action. Keep the scan surface clear of photography.
- **Schedule and profile.** Lead with the next session or an action to book one. Put branch and date above booking slots. Let time buttons wrap on phones and give selected slots a recognizable state in grayscale. Group the member’s name, plan, and expiry date before tier and loyalty details.
- **Staff workspaces.** Use the same wordmark, ink actions, active navigation, and heading treatment as the member portal. Keep the current employee and sign-out in the header. Place branch and date filters near their figures. Keep receipt line items, discount, and paid total together.

## Animation

Use Nuxt modules for frontend animations. Do not write custom CSS for animations. Prefer the existing component transitions for hover, menus, and overlays. Keep the module’s standard duration and easing for shared components. Use its reduced-motion behavior and preserve immediate feedback for the action. [Nuxt UI motion guidance](https://ui.nuxt.com/docs/getting-started/theme/design-system#motion)

## Review

Review new or revised screens at narrow, tablet, and desktop widths. Check the primary action, text wrapping, navigation, focus, loading and empty states, and toasts for failed actions. Compare pages that share a layout or component to verify that the same treatment is applied consistently.
