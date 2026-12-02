# Edudeen Luxe design system

Reference prototype: `docs/design/Edudeen_Luxe_UI.html` (open in a browser;
52 screens, buyer + seller, light/dark, English/Urdu RTL). **The HTML is the
source of truth for layout, spacing, motion and copy tone.**

## Brand (from the app icon)
| Token | Value | Use |
|---|---|---|
| `Luxe.brand` | `#144474` | primary navy (= `AppColors.primaryColor`) |
| `Luxe.ink` | `#0A2342` | deepest navy, dock/selected pills |
| `Luxe.royal` | `#1F5A9C` | lighter blue accents, hero gradients |
| `Luxe.gold` / `goldLight` / `goldDeep` | `#D4AC00` / `#F3DB6B` / `#9C7C00` | CTAs, highlights, badges |
| `Luxe.ivory` | `#F7F4EC` | light background |
| `Luxe.midnight` | `#060F1F` | dark background |

Display serif = **Fraunces** (bundled). Body = Inter/Manrope. Urdu = Noto
Nastaliq (theme switches family + line height). Text styles `display*` and
`headlineLarge/Medium` are serif; everything else is sans.

## Code map (`lib/core/design/`)
| File | What |
|---|---|
| `luxe.dart` | colours, gradients, shadows, `Luxe.seg()` timeline helper |
| `edudeen_logo.dart` | `EdudeenLogo` (vector, draw-in via `progress`), `EdudeenLogoTile` (white app-icon tile; `translucent` = frosted chip) |
| `edudeen_logo_paths.dart` | generated bezier paths traced from the icon |
| `luxe_widgets.dart` | `LuxeButton` (gold/ink/ghost/danger, sheen), `LuxeField` (floating label, `dark`), `GlassCard`, `LuxeNightBackdrop`, `LuxeBadge`, `LuxeSectionHeader`, `LuxeSegmented`, `LuxeDock` |

## Rules
1. No hand-styled gold buttons, cards or tabs: use the widgets above.
2. Dark screens (splash, onboarding, auth, Premium, course hero) use
   `LuxeNightBackdrop` + `dark: true` on fields/ghost buttons/segmented.
3. Every screen keeps loading skeleton, error + Retry, empty state, validation,
   44 px tap targets, RTL-safe (`EdgeInsetsDirectional`, `AlignmentDirectional`).
4. Motion: staggered rise on first paint, sliding dock/segment thumbs,
   count-up numbers, filling bars/rings. Keep durations 250-600 ms; never
   animate money values on the device (numbers come from the server).
5. Buyer strings use `.tr` (add Urdu to `lib/core/i18n/app_translations.dart`);
   seller screens stay English.
6. Do not change behaviour, routes, API calls or controllers in a design pass.
