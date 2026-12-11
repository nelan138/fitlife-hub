# FitLife Hub style guide

## Design reference

Use Dribbble’s homepage as the reference for visual hierarchy. The homepage groups a prominent headline with a primary action, places short category links together, and gives each item in the work gallery a consistent image and caption. [Dribbble homepage](https://dribbble.com/)

### Observed desktop styling

At a 1440 px viewport the homepage uses a white canvas and deep ink text (`#0D0C22`). The hero headline’s computed style is **Mona Sans, expanded, weight 600, 52 px with a 62.4 px line height**. One phrase carries a pink accent. The headline and dark pill action sit on the left, with a separate rounded image panel on the right. Below the hero, compact pill controls sit above the gallery. [Reference homepage](https://dribbble.com/)

## Applying the reference to FitLife

| Homepage pattern | Member portal treatment |
|---|---|
| One prominent action near the headline | Give the next PT session the most space. Keep the appointment time, trainer, branch, and schedule action together. |
| Short category links | Group real destinations in a searchable gallery. Show four previews in a wide layout, two on a tablet, and one on a phone. Place the caption and destination link below each preview. |
| Repeated items with consistent captions | Give each recent activity row the same reading order, starting with the session or visit, followed by the trainer or branch and the date and time. |

Keep the overview’s navigation close to the wordmark, with account actions on the opposite edge. Use the slim blush band for current membership status. In the main feature, Training and Membership switch the headline, supporting details, photograph, and destination together. On phones, collapse header links into a menu and omit the large feature photograph so actions stay within reach.

The website spec defines the member tasks. FitLife uses the reference’s ink, white space, headline shape, and pill actions. Rose marks the hero accent. Violet and lavender remain available for FitLife icons and the gate pass. [Member website spec](../context/website_spec.md) · [Project theme](../../app/assets/css/main.css)

## Color, type and layout

| Element | FitLife treatment |
|---|---|
| Gate canvas | Ink navy `#0F142B` with a white instruction. Use pale lavender for the scan target outline so it stays visible against navy. |
| Portal canvas | White with ink text. Use blush for selected navigation and ink with white text for the primary action. |
| Status | Reserve green for a successful scan or confirmed booking and red for a denied scan or failed action. Pair each color with a plain-language result and a recognizable icon. Violet identifies actions and selection. |
| Typography | Use **Mona Sans Expanded Semibold** for page and feature headings, **Inter** for names, controls and tables, and **Barlow Condensed** for the FitLife wordmark. Start the gate prompt at 64 px on a kiosk and body text at 16 px on a phone. Test Vietnamese diacritics with labels such as “Quét thẻ” and “Đã ghi nhận giờ vào” before fixing the line height. |
| Spacing and shape | Start with 16 px mobile gutters, 24 px between groups and pill-shaped primary actions. Give one prominent block to the next appointment. Keep history and staff records in aligned rows with consistent date and time columns. |

## Apply it to the first screens

- **Sign-in · `/login`** — Center the form in the left column and place registration guidance in a curved welcome panel on the right. Below 48rem, stack the form above the panel.
- **Gate · `/dashboard#gate`** — Put the branch and gate name at the top, a large scan icon and “Scan to enter” in the center, and the card or QR instruction directly below. On a scan, replace the central prompt in place with a check and “Entry recorded”, or an error icon, the reason and the next step. Give “Exit recorded” its own wording. Keep photos off this screen so the message is legible from the queue.
- **Schedule · `/dashboard#bookings`** — Lead with the next session’s date and time, then trainer and branch. If there is no session, give that space to “Book a PT session”. In the booking flow, keep branch and date above the time slots. On a phone, stack the filters and let time buttons wrap. A selected slot should remain identifiable in grayscale.
- **Member profile · `/members/[id]`** — Put the member’s name, plan and expiry date together. Place tier and loyalty points underneath. Let long names and branch labels wrap. Keep the bold display face for the page title and use body type for personal details.

For Nuxt UI, map the proposed palette to the semantic primary, neutral and status colors. Use the existing Lucide collection for scan, check and error icons. A useful first review is to read the gate result at the intended viewing distance, then complete a booking on a narrow phone with a long Vietnamese trainer name.

## Staff workspaces

Use the member portal’s wordmark, ink pill actions, blush navigation and expanded headings across the operational screens. Keep the current employee and sign-out action in the header. The staff menu runs down the left on desktop and opens from a labelled button on smaller screens.

Place branch and date filters beside the figures they affect. A receipt should show its line items, discount and paid total together. Keep wide tables inside a horizontally scrollable container and make empty results, pending saves and rejected actions visible next to the controls.
