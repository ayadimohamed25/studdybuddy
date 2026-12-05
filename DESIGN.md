# StudyBuddy — Design system

Source: Stitch project **"StudyBuddy Student Productivity App"** (`projects/14598542196263794216`, mobile, light mode).
Code: [`lib/core/theme/app_theme.dart`](lib/core/theme/app_theme.dart) implements these tokens. Widgets read colors and text styles from `Theme.of(context)`. Don't hardcode hex values in widgets.

Mood: calm and academic. Warm off-white canvas, deep teal actions, soft-shadowed white cards, no borders on cards or fields.

## Color tokens

| Token | Hex | Use |
|---|---|---|
| `primary` | `#00655C` | Filled buttons, links, focus ring, progress |
| `on-primary` | `#FFFFFF` | Text and icons on primary |
| `primary-container` | `#0D8075` | Brand tile, avatar, accents, pressed primary |
| `on-primary-container` | `#E0FFF9` | Text and icons on primary-container |
| `primary-fixed` | `#95F3E5` | Light teal highlights |
| `inverse-primary` | `#79D7C9` | Primary on dark surfaces |
| `secondary` | `#4E5F78` | Secondary text, icons in fields, metadata |
| `secondary-container` | `#CFE1FE` | Subtle info pills |
| `on-secondary-container` | `#53647C` | Text on secondary-container |
| `tertiary` (accent) | `#006743` | Success, correct answers |
| `tertiary-container` | `#218159` | Success tiles |
| `on-tertiary-container` | `#E3FFEC` | Text and icons on tertiary-container |
| `background` / `surface` | `#F9F9F7` | Scaffold, app bar |
| `surface-container-lowest` | `#FFFFFF` | Cards, dialogs, sheets |
| `surface-container-low` | `#F4F4F2` | Text field fill, inset panels |
| `surface-container` | `#EEEEEC` | Empty-state disc, neutral chips |
| `surface-container-high` | `#E8E8E6` | Secondary (tonal) buttons |
| `surface-container-highest` | `#E2E3E1` | Progress track |
| `on-surface` | `#1A1C1B` | Headings and body text |
| `on-surface-variant` | `#3E4947` | Long body text |
| `outline` | `#6E7977` | Rare dividers |
| `outline-variant` | `#BDC9C6` | Decorative lines only |
| `error` | `#BA1A1A` | Errors, destructive actions, wrong answers |
| `error-container` | `#FFDAD6` | Error banners and wrong-answer wash |
| `on-error-container` | `#93000A` | Text on error-container |
| `inverse-surface` | `#2F3130` | Snack bars |

Stitch overrides: primary `#0D8075`, secondary `#4A5B73`, tertiary `#2D8A61`, neutral `#FBFBF9`.

### Subject accents

The fixed 8-color palette in `SubjectRules.palette` (F2 spec). The first four are the Stitch subject accents, and the last four were added in the same muted, warm tone. Every accent passes 3:1 against white, for the stripe, the icon and the white ✓ on a swatch.

| Name | Accent | Contrast on white | 14 % tint on white (icon tile) |
|---|---|---|---|
| Sage | `#2D8A61` | 4.3:1 | `#E2EFE9` |
| Terracotta | `#D96B43` | 3.4:1 | `#FAEAE5` |
| Periwinkle | `#486581` | 6.1:1 | `#E5E9ED` |
| Mustard | `#C07D1E` | 3.4:1 | `#F6EDDF` |
| Teal | `#0D8075` | 4.8:1 | `#DDEDEC` |
| Plum | `#8B5A8C` | 5.3:1 | `#EFE8EF` |
| Rose | `#B5526A` | 4.8:1 | `#F5E7EA` |
| Indigo | `#5B5FA8` | 5.8:1 | `#E8E9F3` |

A subject's color appears as a 6 px left stripe on its card and as a 14 % tint behind its icon (`color.withValues(alpha: 0.14)`). Accents are for graphics only: Terracotta and Mustard are under 4.5:1, so never use an accent for body text. Subjects created with the earlier palette keep their stored color and display it unchanged.

**Feedback colors (F3 quiz):** correct uses `tertiary` / `tertiary-container`, wrong uses `error` / `error-container`. Always pair the color with an icon and a text label, never color alone.

## Typography

Fonts are bundled in `assets/google_fonts/` (OFL) and loaded with `google_fonts`. Runtime fetching is off.

| Role | Font | Size / line height | Weight | Flutter style |
|---|---|---|---|---|
| Display | Plus Jakarta Sans | 34/42 (mobile 30/38), −0.02em | 700 | `displaySmall` |
| Headline lg | Plus Jakarta Sans | 26/34, −0.015em | 600 | `headlineLarge` |
| Headline md | Plus Jakarta Sans | 22/28, −0.01em | 600 | `headlineMedium` / `headlineSmall` |
| Headline sm | Plus Jakarta Sans | 18/24 | 600 | `titleLarge` (app bar, card titles) |
| Title | Plus Jakarta Sans | 16/22 | 600 | `titleMedium` |
| Body lg | Plus Jakarta Sans | 16/24 | 400 | `bodyLarge` |
| Body md | Plus Jakarta Sans | 14/22 | 400 | `bodyMedium` |
| Body sm | Plus Jakarta Sans | 13/18 | 400 | `bodySmall` |
| Label lg | Inter | 14/20, +0.01em | 600 | `labelLarge` (buttons) |
| Label md | Inter | 12/16, +0.02em | 500 | `labelMedium` (metadata) |
| Label sm | Inter | 11/14, +0.04em | 600 | `labelSmall` (pills, overlines) |

## Spacing

4 px base. Tokens: `xs` 4 · `sm` 8 · `md` 12 · `lg` 20 · `xl` 32. Screen margin 20 px (16 px minimum), gutter 16 px (12 px compact). Gap between list cards: 8–12 px. Focused content (auth, profile, quiz) is capped at 480 px wide.

## Shape and elevation

| Element | Radius | Elevation |
|---|---|---|
| Buttons, text fields, small tiles, menus, snack bars | 12 px | none (filled button: elevation 1) |
| Cards, dialogs, auth/profile panels, FAB | 16 px | soft shadow: `0 2 8 rgba(17,29,46,.06)` + `0 1 2 rgba(17,29,46,.02)` |
| Bottom sheets | 24 px top corners | — |
| Pills, avatars | full | — |

## Components

- **Filled button (primary):** `primary` fill, white Inter 15/600 label, 48 px tall, 12 px radius, full width in forms. While loading it shows a spinner inside and is disabled.
- **Tonal button (secondary):** `surface-container-high` fill, `on-surface` text, no border, 48 px. Destructive variant: `error` text on `error-container` at 50 %.
- **Text button / link:** `primary` text, Inter 14/600, at least 48 × 48 px touch target.
- **Text field:** filled `surface-container-low`, **no border** at rest, 12 px radius, 20 px leading icon in `secondary`, floating label. Focus shows a 2 px `primary` ring. Error shows a 1–2 px `error` ring plus the message under the field.
- **Card:** white, 16 px radius, soft shadow, 16–20 px padding, the whole card is tappable (ink ripple).
- **Subject card:** 6 px left stripe in the subject color, a 44 px tinted icon tile, the name in `titleLarge`, and a ⋮ menu (Rename / Delete).
- **Note card:** title in `titleLarge`, a 2-line preview in `bodyMedium`/`secondary`, and a 🕒 "Edited …" row in `labelMedium`.
- **Auth layout:** a centered brand mark (white 80 px disc with soft shadow around a 56 px `primary-container` tile with a school icon), a centered headline-lg title and `secondary` subtitle, the form in a white card, and links below the card.
- **Empty state:** a 64 px `surface-container` disc with a `primary` icon, a `titleLarge` title, a `secondary` message and one primary button.
- **Error state:** an icon, the message and a tonal **Retry** button.
- **Snack bar:** floating, `inverse-surface`, 12 px radius.

## Navigation

A top app bar with a back arrow (no bottom navigation bar in v1). Primary creation actions use an extended FAB (`primary`, 16 px radius).

## Accessibility

- Text contrast is at least 4.5:1. `primary` on white is 7.0:1 and `secondary` on `background` is 6.2:1, and `on-primary-container` on `primary-container` is 4.6:1.
- Touch targets are at least 48 × 48 px. Icon-only buttons have tooltips.
- Focus is always visible (the 2 px ring on fields, the default overlay on buttons).
- Color is never the only signal (quiz answers also use ✓ / ✗ icons and text).

## Stitch screens and scope

The Stitch project also contains screens outside the v1 specs: Dashboard, Quizzes list, Add/Edit Quiz, Settings and Profile Setup. Some screens also carry decorations outside scope: streaks, mastery %, quotes, filter chips, tags, pins, attachments and quiz timers. **Don't build these.** Only the specs in `docs/specs/` define features. Use Stitch for look and feel only.
