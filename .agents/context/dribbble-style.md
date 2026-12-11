# Dribbble Style Reference

## Scope and evidence

This reference covers Dribbble’s public, signed-out interface. The sample includes the homepage, shot browsing and search controls, the designer directory, and sign-in. Gallery thumbnails, portfolio previews, artwork shown beside sign-in, and sponsored or external pages are outside the sample. For cards that contain submissions, the evidence is the frame, metadata, and controls supplied by Dribbble. [Homepage](https://dribbble.com/) · [Browse](https://dribbble.com/shots) · [Search](https://dribbble.com/search/dashboard) · [Designers](https://dribbble.com/designers) · [Sign in](https://dribbble.com/session/new)

The homepage and search observations come from the public web crawl. The measurements below come from HTML and linked CSS for Browse, Designers, and Sign in. Breakpoints and interaction states are read from those stylesheets. Live browser rendering and interactive verification were unavailable, so `unobserved` marks details that the available evidence could not establish. [Stylesheet references](#stylesheet-references)

## Page structure

| Surface | Dribbble interface |
| --- | --- |
| Home | Global navigation and account actions sit above an announcement, a lead section with one prominent action, and a separate discovery area. Discovery places search and category controls ahead of the gallery. Current hero type, geometry, and motion are `unobserved` in this review. |
| Browse and search | The header combines the wordmark, search, navigation, and account actions. Search context and result controls sit above the results. Filters share a toolbar with an overflow row. The filter dialog groups fields and gives Apply a sticky footer. |
| Designers | A short heading and description introduce the directory. Search and filters sit above a vertical list of cards. Each card groups identity, metadata and actions, with a preview strip below. Breadcrumbs establish location. |
| Sign in | The form is centered in a narrow column. The page places a wordmark above it, uses a single full-width Continue button, and puts account-switching links below. The optional media sidebar has its own attribution. |
| Footer | The upper row groups the wordmark, site links, and social icons. Secondary links use a separate, muted row. Groups wrap or stack as space shrinks. |

An earlier repository note recorded the homepage hero at 1440 px as 52 px Mona Sans Expanded, weight 600, with a 62.4 px line height. That measurement describes the earlier snapshot. Use the current sample above for the evidence established in this review.

## Typography and color

| Element | Declared style |
| --- | --- |
| Body | Mona Sans, then Helvetica Neue, Helvetica, Arial, and sans-serif. Body uses 16 px, weight 400, and a 28 px line height. |
| Directory and browse titles | 20 px on narrow screens and 24 px from 768 px, with a 29 px line height at the wider size. The directory title uses weight 700. The browse title uses weight 400 with weight 700 for emphasis. |
| Section and auth headings | The directory’s content headings use expanded Mona Sans, weight 600, and 1.2 line height. Sign-in uses 24 px, weight 700, and 29 px line height. |
| Supporting text | Sign-in copy uses 14/17 px and legal text uses 12/15 px, both weight 400. Gallery captions use 14/17 px at weight 500 with a single-line ellipsis. Gallery counts use 12 px at weight 500. |
| Navigation and actions | Desktop navigation uses 14/30 px at weight 600. Compact menu links use 18/22 px at weight 700. Filled buttons use 13 px at the base size and 14 px at medium, at weight 600. |
| Light canvas and text | White `#FFFFFF` canvas, `#0D0C22` body ink, `#060318` navigation ink, and `#524B63` or `#6E6D7A` for secondary text. |
| Quiet surfaces and accent | `#F3F3F6` search fill and selected search suggestion background, `#FAF9FB` tinted surfaces, and `#ECEBF0` dividers or image placeholders. The search action uses `#EA4C89`, with `#EC5E95` on hover. |
| Theme and statuses | Light surfaces are established by the sampled declarations. A site-wide dark theme, status palette, and error or success toast appearance are `unobserved`. |

## Space, shape, and imagery

| Element | Declared style |
| --- | --- |
| Main container | The shared container defaults to a 1440 px maximum including padding. The Browse gallery uses a full-width variant. The footer uses a separate 1200 px content maximum and 24 px side padding, increasing to 32 px from 768 px. |
| Spacing | Gallery cards use an 8 px gap between the image and caption row, with 36 px between cards. Filter chips sit 8 px apart. The sign-in form uses 24 px between groups and 8 px within its field group. Directory result cards use a 32 px gap, reduced to 24 px below 768 px. |
| Buttons and pills | Filled buttons use a pill radius, a 1.5 px border, an 8 px internal gap, and 40 px height at the base size or 48 px at medium. Directory topic pills use 31 px height and 16 px horizontal padding. |
| Inputs and dividers | Standard inputs use an 8 px radius, a 1 px border, and a 40 px height. The sign-in input uses the 47 px large variant. The desktop search masthead uses a 1 px divider from 768 px. |
| Cards | The directory card base has a white surface, a 1 px `#F3F3F4` border, an 8 px radius, and a light `0 1px 10px` shadow at 2% opacity. Directory result cards use square corners below 768 px. The directory’s steps cards use a 16 px radius and 24 px padding before the wide breakpoint. |
| Media and placeholders | Dribbble’s thumbnail frame defaults to 4:3, crops with `object-fit: cover`, and uses a neutral placeholder. Browse’s outer frame rounds to 12 px and clips the media and overlay together. Captions sit beneath the frame. The sign-in sidebar is declared 400 px wide with center-cropped media. Its imagery is excluded from styling evidence. |
| Icons and avatars | Browse count icons are 16 px, header action glyphs are 24 px, and footer social icons are 18 px. Browse author avatars are 24 px and circular. Directory profile avatar slots are 44 px below 768 px and 60 px from 768 px. A named site-wide icon set and uniform stroke width are `unobserved`. |

## Responsive layout

This table applies the published media rules to representative viewport widths. Gallery column counts are derived from the declared gutter, 270 px minimum card width, and 36 px gap. Actual layout rectangles and scroll behavior are `unobserved`.

| Rule | 390 px | 768 px | 1024 px | 1440 px |
| --- | --- | --- | --- | --- |
| Shared header height and side gutter | 58 px / 16 px | 58 px / 16 px | 92 px / 40 px | 92 px / 40 px |
| Header arrangement | Menu button and full-width search beneath the header | Menu button and search beneath the header | Menu button and search in the main row | Inline links and search in the main row |
| Browse gallery columns, derived | 1 | 2 | 3 | 4 |
| Directory preview strip | Horizontal overflow | Horizontal overflow | Grid | Grid |
| Sign-in layout | One column | One column | Form and media sidebar | Form and media sidebar |

The header switches search placement at 790 px and exposes inline navigation at 1205 px. The directory topics wrap from 768 px and scroll horizontally below it. The directory preview strip becomes a grid at 920 px. Sign-in introduces its sidebar at 960 px. At 1600 px, the Browse gallery raises its minimum card width to 340 px. The footer’s lower row becomes horizontal at 768 px and the upper row follows at 920 px.

## Interaction, layers, and feedback

| Pattern | Evidence |
| --- | --- |
| Hover and focus | Filled ink buttons change from `#0D0C22` to `#3D3D4E` under their hover or focus styling rule. The header search gets a white surface and a 3 px pale accent outline in its hover and input-focus rules. Keyboard focus on a checkable filter pill uses a 2 px ink outline with a 2 px offset. |
| Selected, disabled, and pending | Selected filter pills fill with light gray. Auth stylesheet rules give disabled buttons 60% opacity and disabled inputs a tinted surface. Button loading draws a centered spinner inside the existing button bounds. Transient pressed behavior is `unobserved`. |
| Menus and dialogs | Desktop navigation menus use an 8 px radius, a translucent 1 px border, and a `0 15px 50px` shadow at 10% opacity. Search suggestions use an 8 px radius and a similarly soft shadow. The filter dialog declares a 475 px maximum and groups fields above a sticky Apply area. |
| Surfaces and stacking | Header and filter toolbar are sticky. Stylesheet layer variables put the toolbar behind the header and the dialog above both. The navigation scrim uses black at 50% opacity. The shot action overlay uses a gradient over the lower part of the media and reserves opacity changes for pointer hover. |
| Motion | Declared examples include a 150 ms pill color transition with custom cubic Bézier easing, a 300 ms gallery overlay fade with `ease`, and a 200 ms desktop menu fade with `ease-in-out` and a 50 ms delay. The search autocomplete stylesheet disables its panel transition for reduced motion. A site-wide reduced-motion policy is `unobserved`. |
| Loading and empty results | Browse provides thumbnail, avatar, and caption skeletons. The directory provides skeleton cards and dims existing results while its list resets. Browse includes an explicit no-results title with explanatory copy in the results area. |
| Feedback gaps | Actual opening and dismissal of overlays, keyboard navigation, validation errors after submission, toasts, and action confirmations are `unobserved`. Account-required workflows were outside the public sample. |
| Data display | Directory cards put short labels and icons next to rating, price, and other metadata. Browse puts compact counts beside icons at the end of each card’s caption row. Table density, chart styling, currency alignment, and report legends are `unobserved` in these surfaces. |

## Stylesheet references

- Browse shell, type, and controls. Look for `.site-nav`, `.filter-bar`, `.btn2`, `.shot2-item-grid`, and `.search-masthead`. [Browse stylesheet](https://cdn.dribbble.com/assets/infinite-shots-pages/index-51a82d05b5ae8eb120184653096eb7b41a619d6be5ce6dd49d7979b6f98f7768.css) · [Search masthead stylesheet](https://cdn.dribbble.com/assets/shot-search-290d997e7890d0ae9cd56d5c0c8e5c8a4b8d3f9bd92f9280a73256588a69ba6d.css)
- Footer, result cards, and sign-in. Look for `.site-footer__container`, `.resume-user-card`, `.hire-pages-hero__heading`, `.auth-layout`, and `.auth-screen`. [Browse supplementary stylesheet](https://cdn.dribbble.com/assets/infinite-shots-pages/async-69f4ea499dee9a22cde2734fc3408a8bac3a21248fce007ecf14d9d156cfe53b.css) · [Directory stylesheet](https://cdn.dribbble.com/assets/designer-search-60896e2bf96def8d8a277d66671c8abe6643496d158d36fdd8529d2384817134.css) · [Directory landing stylesheet](https://cdn.dribbble.com/assets/landing-pages/hire-pages-6eec78a9684958cc898587b1a589d942f98204c275822374021eab34b3357ad1.css) · [Sign-in stylesheet](https://cdn.dribbble.com/assets/auth-v2-62b29019eeb4921190c51e00fafc0c7691709424bf911c7503a23df353117864.css)
- Autocomplete motion rules. [Autocomplete stylesheet](https://cdn.dribbble.com/assets/vite/assets/site-nav-autocomplete-CW8pqwUR.css)
