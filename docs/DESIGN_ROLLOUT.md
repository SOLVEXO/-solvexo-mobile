# Design rollout checklist

Tick a row only when the Flutter screen matches the HTML prototype
(`docs/design/Edudeen_Luxe_UI.html`, sidebar id in the 1st column) in light,
dark and Urdu RTL, with all states (loading / error / empty).

Status: **DONE** = in this branch; **TODO** = restyle with the Luxe widgets.

## Foundation
| Item | Status |
|---|---|
| Tokens, vector logo, shared widgets (`lib/core/design`) | DONE |
| Palette + typography (navy/gold, Fraunces display) | DONE |
| Animated splash | DONE |
| Onboarding | DONE |
| Floating dock (buyer + seller shells) | DONE |

## Auth (dark)
| HTML id | Flutter module | Status |
|---|---|---|
| role | `welcome` stays the seller-only landing; buyers go straight to guest Home | N/A (flow decision) |
| login | `login` (+ `auth_tabs`) | DONE |
| signup | `signup` | DONE |
| otp | `otp` | DONE |
| forgot / reset | `forget_password`, `reset_password`, `new_password` | DONE |
| maint | `maintenance` | DONE |

## Buyer
| HTML id | Flutter module | Status |
|---|---|---|
| b-home | `home` | DONE (light, Urdu RTL, text 1.3; dark pending the theme switch) |
| b-browse / b-filters | `search`, `category`, `sub_category` | DONE for `search` + filter sheet (category / sub_category still use the old list styling) |
| b-product | `product_details` | DONE (reviews list keeps its old inner styling) |
| b-store | `storefront` | DONE (Reviews tab from the public paged endpoint; shown only when the store has reviews) |
| b-cart | `cart` | DONE (no Saved-for-later section: Move to Wishlist is the equivalent) |
| b-checkout / b-success | `checkout`, `payment`, `manual_transfer` | checkout + success DONE (the 3-step stepper — 2 for digital-only — differs from the HTML's 4 steps on purpose: the real checkout is one page and payment is the buttons at the bottom); `payment` / `manual_transfer` (bank proof upload card) TODO |
| b-orders / b-order | `myorders`, `ordertracker` | DONE for list + detail (currency fixed); the cancel/return confirm dialogs are stock |
| b-return | `refund_request` | DONE (checked EN 1.0/1.3, UR 1.3) |
| b-library | `library` | DONE (light, Urdu); progress rings use real progress |
| b-player / b-cert | course player + certificate screens | DONE (ring, outline, certificate card; checked EN 1.0/1.3, UR 1.3 for the player) |
| b-account / b-settings | `profile`, `settings`, `edit_profile`, `change_password` | DONE (no seller-switch card: no data source); Delete dialog restyled |
| b-wishlist | `wishlist` | DONE |
| b-premium | premium screens | DONE |
| b-children | children screens | DONE (list + limit meter; the add/edit sheet keeps its Material form) |
| b-notifs | `notifications` | DONE (`notification_preferences` not restyled) |
| b-chat | `support_chat` | DONE |
| b-addresses | `address` | DONE (`map_picker` not restyled) |
| b-review | review form (`reviews_view`) | DONE (`my reviews` list was done earlier) |
| b-delete | delete-account dialog in `profile` | DONE |

## Seller (English only)
| HTML id | Flutter module | Status |
|---|---|---|
| s-dash | `seller_home` | DONE (EN 1.0/1.3; loading, populated, error card; seller shell: 5 tabs + More) |
| s-orders / s-order | `seller_orders` | DONE (EN 1.0/1.3; loading, error+Retry, populated; empty via widget test; status sheet restyled) |
| s-products / s-add | `seller_products`, `add_seller_product` | DONE (EN 1.0/1.3; list: populated, loading, error, empty; wizard: type + details, validation errors. Not in the app today, so not built: row menu "View on store" / "Delete", bulk change price, 6-step wizard with review step, autosave restore, 20 photos with reorder, shipping step with its own 50 kg field) |
| s-edit | `edit_seller_product` | DONE (EN 1.0/1.3; status badge, Edudeen note, past-sales warning on delete; no Duplicate / visibility toggle in the app today) |
| s-analytics | `seller_analytics` | DONE (session 8) |
| s-more | `seller_settings` (menu) | DONE (store card, five groups, every old destination kept; Customers, Reviews, Course builder, Payout method rows hidden: no screen of their own) |
| s-inventory | inventory screens (`seller_inventory`) | DONE (EN 1.0/1.3; populated, loading, error, empty; stat cards are not filters, no sort or CSV export in the app today) |
| s-returns | `seller_returns` | DONE (EN 1.0/1.3; populated, loading, error, empty; drawer, reject validation, approve, mark received run live on seeded local data) |
| s-finance | `seller_finance` | DONE (EN 1.0/1.3; tiles, wallet hero, statement + CSV share, fee estimate, transactions, history, schedule, tax reports; payout request validated live: the local API refuses the payout with a 500 because local Mongo is not a replica set, nothing was paid) |
| s-payout | payout method screen in `seller_finance` | DONE (list + add/edit sheets in Finance; validation shown live; only last 4 shown) |
| s-messages | `seller_messages` | DONE (EN 1.0/1.3; inbox populated, loading, empty (archived, no match), actions sheet; chat is the shared Luxe chat from the buyer sessions; the controller has no error state, so none is shown) |
| s-customers, s-reviews | no seller screen | NOT BUILT (the app has no screen for them; see docs/DESIGN_GAPS.md) |
| s-students / s-course | course builder + students (`seller_course`) | DONE (session 9: stat cards, status chips, lesson sheet; signature draw and a cancel/retry path for image upload are gaps, see DESIGN_GAPS) |
| s-sales | platform sales / offers (`seller_platform_sales`) | DONE (campaign cards, Live / Coming soon, Choose products sheet; empty, loading, error in code; not captured live because the local store has no campaign; no earnings figures or conflict dialog: see DESIGN_GAPS.md) |
| s-plan / s-expired | `seller_platform_plans`, `seller_plan_expired` | DONE (session 9: Compare plans, Add-ons sheet and plan-change sheet restyled; status card, usage meters amber at 80% and red at 100% with a widget test at 1.0 and 1.3, loading and error with Retry live; no plan card for the demo store (no subscription); billing, add-ons and comparison are hidden while digital purchases are off; the expired screen is restyled but not reachable live) |
| s-settings | store settings (`seller_store_settings`) | DONE (EN 1.0; form, dirty save bar with Discard, inline server validation checked live) |
| s-shipping | `seller_shipping` (in `seller_store_settings`) | DONE (EN 1.0; read-only zones + own delivery days) |
| s-notifs | `seller_notifications` (this is the preferences screen; the bell opens the shared notifications list) | DONE (session 9) |
| s-notif-prefs | seller notification preferences | DONE (session 9: error + Retry instead of all-on defaults; Payouts/Earnings topics are a gap) |
| s-stores | `seller_stores` | DONE (session 9: picker only for 2+ stores; the fake "Starter Plan" badge is gone) |
| s-onboard | `seller_onboarding` | DONE (session 9: 4 steps; the Go live copy no longer promises verification; plan and payment step is a gap) |
| s-coupons | `seller_coupons` | DONE (list with status filters, campaigns tab, create/edit sheet with inline validation; checked at 1.3; no scope / first-order / visibility fields in the app today) |
| s-loyalty | `seller_loyalty` | DONE (EN 1.3; overview, program, members, rewards checked; member and reward sheets keep their earlier styling, no plan-locked card because the app has no loyalty plan check) |
| s-promos, s-promo-new, s-promo-detail | `seller_promotions` | DONE (list + detail checked live at 1.3; create form restyled, hidden live because digital purchases are off; the list has no error state of its own, and the form has no product picker or pro-rata refund note: not in the app, see DESIGN_GAPS.md) |
| s-seo | `seller_seo` (+ `seller_seo_products`) | DONE (session 8) |
| s-banners | `seller_store_banners` | DONE (session 8) |
| s-store-profile | `seller_store_profile` | DONE (session 8) |
| s-edit-profile | `seller_edit_profile` | DONE (session 9) |
| s-password | `seller_password_security` | DONE (session 9: rules checklist; fake "Last sign-in" line removed) |
| s-activity | `seller_activity_log` | DONE (session 9: error + Retry added) |

## AI Studio (English only)
| HTML id | Flutter module | Status |
|---|---|---|
| ai-hub | `ai_studio` hub (`AiStudioHubView`) | DONE (session 10: EN 1.0/1.3; credits card from the server with amber meter at 80% and red at 100% checked live, tool tiles with server costs, history icon, error card + Retry live, loading skeleton; Buy more credits hidden while digital purchases are off; no next-reset date, the server sends only the last reset) |
| ai-history, ai-detail | `AiStudioHistoryView`, `AiGenerationDetailView` | DONE (session 10: EN 1.0/1.3; tool filter chips, Done / Failed / Running, paging, empty (filtered), error + Retry, loading; detail with input rows, output cards with Copy, Use This, image before/after (was blank); no Regenerate on the detail and no status filter: see DESIGN_GAPS) |
| ai-listing | `ListingWriterView` | DONE (session 10: form, skeleton, result, error + Retry, AI off, insufficient credits checked live against the local API + mock provider) |
| ai-price | `PriceOptimizerView` | DONE (session 10: advisory note, server figures only, no range bar: see DESIGN_GAPS) |
| ai-worksheet | `WorksheetBuilderView` | DONE (session 10: same form and behaviour; the buyer trial shares the output cards and was not otherwise changed) |
| ai-seo | `SeoBoosterView` | DONE (session 10: plan-locked card in code and tests; the API has no plan check on SEO generate, so it cannot be triggered live: see DESIGN_GAPS) |
| ai-email | `EmailCampaignView` | DONE (session 10: plan-locked card checked live on the free-plan seller; draft only, no audience or send: see DESIGN_GAPS) |
| ai-image | `ImageEnhancerView` | DONE (session 10: photo drop zone, before/after, running / done / failed; the live enhance is refused locally because upload URLs are 127.0.0.1, so running and done were checked on seeded History; no notification when ready: see DESIGN_GAPS) |

## Final seller sweep (session 11)
Every seller row above is DONE or listed in `DESIGN_GAPS.md`. The sweep opened all 38 seller routes
(dashboard to AI Studio, each tool) on the iOS simulator at text 1.0, text 1.3 and a forced 360 pt width
and read the debug log for overflow (none). Also checked live: store picker with two stores, plan-expired screen,
seller-scope maintenance banner + error/Retry, switch to buyer and back, course video upload (progress, cancel,
network failure, retry), payout sheets at 1.3, a successful password change (new tokens stored, session stays,
old password refused), AI image enhance running then done.

Seller code is now Luxe only: no `AppColors`, `CustomText`, `CustomTextField`, raw `AppBar` or `AppFontSize`
left (guarded by `test/seller/seller_sweep_rules_test.dart`); old loyalty / analytics / store-profile text and colours
use theme colours; loyalty sheets use `LuxeField`; the course builder and students screens use the Luxe app bar;
the maintenance banner is gold, not lilac. Removed as unreachable (no import, route or test):
`product_status_badge.dart`, `product_type_badge.dart`, `store_profile_shimmer.dart`.
360 pt was forced with a local-only `DEV_FORCE_WIDTH` define (not committed), because no simulator is 360 pt wide.

## Shared / buyer rows added with the 88-screen prototype
| HTML id | Flutter module | Status |
|---|---|---|
| sh-overlays | shared Luxe dialogs / sheets / toasts / states (`core/design/luxe_overlays.dart`, `buyer_states.dart`) | DONE (buyer session 3; seller screens still use old inline sheets until restyled) |
| b-messages | `messaging` (inbox + chat) | DONE |
| b-faq | `help_center` | DONE |
| b-contact | `contact_us` | DONE |
| b-notifprefs | `notification_preferences` | DONE |
| b-referrals | `retention` (referrals) | DONE |
| b-bundle | `collections` (bundle, picks, learning paths) | DONE |
| b-map | `map_picker` | DONE |

Suggested order: Auth → Buyer Home/Product/Cart/Checkout → Library/Player →
Account → remaining buyer → Seller Dashboard/Orders/Products → rest.

## Type scale (Luxe v2)
Set centrally in `BaseTypography` (theme), applied to hardcoded styles by a one-off normalisation.
Screen heading 22/w600 - section 17/w600 - card title 14-15/w500 - body 14/w400 (1.4) - caption 12/w400 -
button 15/w600 - price 15-16/w600 - app bar 17/w600. w700 only for the order total. Urdu (Nastaliq) is
scaled 0.92 with a 1.3x line height. Sellers screens are untouched (not yet redesigned).

## Buyer sessions 1-3 (screens not in the HTML)
Pattern used: ivory page, glass back button, serif title, `LuxeSurface` cards, gold CTA, `LuxeField`, `LuxeChip`, shared `BuyerEmpty` / `BuyerError` / `Skeleton`.

| Area | Status |
|---|---|
| Category, sub-category, stores, trending, store page, product preview, my reviews | DONE |
| Messaging inbox + chat, Help centre + FAQ (`LuxeExpandCard`), Contact us, Change password, Notification preferences, Referrals | DONE |
| Shared wishlist, shelf / bundle / picks / learning paths, Worksheet trial, Map picker | DONE |
| Dialogs: `LuxeDialog` (confirm / alert / destructive) used by every buyer flow; `showCustomDialog`, `CustomConfirmDialog`, rationale, account switch, checkout, cart, library resume | DONE |
| Sheets: `LuxeSheet` / `LuxeSheetBody` (handle, serif title, radius 28): language, image picker, delivery option, file picker, review item picker, buy now, login prompt, `CustomBottomSheet` callers | DONE |
| Toast, snackbar, date / time picker, progress indicator (theme) | DONE |
| Shared loading / error / empty: `BuyerSkeleton`, `BuyerError`, `BuyerEmpty` (`BaseEmptyView` / `BaseErrorView` delegate to them) | DONE |
| `get_notified` route (nothing navigates to it), `main_app_bar.dart` (unused) | NOT DONE: dead code, left as is |
| About page body | English only: static content, no Urdu text provided |
| Seller screens, AI Studio | OUT OF SCOPE (later sessions) |

Remaining legacy on the buyer side (counts): `AppColors.*` 89 (mostly shimmer shapes, status colours, `base_view_screen` defaults, `store_status_style`), `Colors.white` 103 (text on gold/ink hero cards), `Colors.black` 28 (shadows), old buttons 2 (dead code), `CustomText(` 68 (neutral wrapper, theme colours).

## Not tested on Android
Buyer session 3 was checked on the iOS simulator only. A debug APK builds, but nothing was run on an Android emulator or phone (none was installed). **Android must be tested before any Play upload.** Untested:
- splash and onboarding
- system back button (and `android:enableOnBackInvokedCallback` / the `PredictiveBackPageTransitionsBuilder` theme: left as is on purpose, predictive back is untested)
- gesture navigation
- keyboard overlap on forms (login, sign-up, address, contact, checkout coupon sheet)
- the floating dock against the system navigation bar (3-button and gesture)
- Urdu RTL and text scale 1.3 on Android fonts
- image picker, permission prompts, share sheet, PDF/image preview on Android

## Local-only data used for testing (not in any repo)
Referrals are switched on, and the preview, bundle, picks, learning-path, FAQ, conversation and wishlist-share rows exist, only in the **local** Mongo database (`edudeen_local`) through `edudeen_api/scripts/seed-local-data.mjs`. No Premium plan exists locally, so the Premium screen shows "No Premium plans right now". Production and staging are unchanged.
