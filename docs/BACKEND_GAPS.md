# Backend gaps found during the Luxe redesign sessions

Every gap below was found while building or testing the app against the
local API (`edudeen_api`). None was fixed in the backend by these sessions
(the redesign has a "no API change" rule). For each one: the endpoint, what is
missing, what the app does today, and how much it matters.

Priority: **High** = wrong or confusing money or data on screen today (the app
works around it); **Medium** = a feature is limited without it; **Low** =
nice to have.

## Money and orders

**P0 (found session 16, app side fixed; the server still has a related risk)**

| # | Endpoint | Finding | What the app does today | Priority |
|---|---|---|---|---|
| B0 | `PUT /api/users/profile` | The profile has two fields: `currencyPreference` (PKR/USD) is the **charge** currency, used by `create-checkout` and the default of `cart/unified`; `displayCurrency` (any ISO code) is **display only** ("Charging never reads these"). The server is correct. The **app** used to write `currencyPreference` when the buyer picked a currency in the display menu, so changing the menu changed what checkout charged (verified: PKR buyer picks USD -> `create-checkout` answered `currency: USD`). Fixed in the app: the menu now writes only `displayCurrency`. | Fixed (session 16). | P0, resolved in app |
| B0a | `POST /api/checkout/create-checkout`, `GET /api/cart/unified` | Residual risk: when `currencyPreference` is `null` the server falls back to **PKR** (`resolveCheckoutCurrency`). Docs 2.2 say the charge currency is `chargeCurrencyFor` (PKR -> PKR, else USD), derived from the buyer's country. There is no `chargeCurrencyFor` in the API code, so a non-Pakistan buyer with no saved preference is charged in PKR (card is offered only for USD). Also any client can still send `currencyPreference` in the `create-checkout` body, which overrides the account (the app never does). | The app never sends it. The server should set `currencyPreference` at signup from the detected country, and ignore a body value that differs from the account, or restrict it. | P0 (server) |

| # | Endpoint | Missing field or check | What the app does today | Priority |
|---|---|---|---|---|
| B1 | `POST /api/checkout/create-checkout` | Each `items[].price` / `totalPrice` is in the **seller's own currency** (`items[].currency`), while `subtotal`, `shippingFee` and `totalAmount` are in the **checkout currency**. The answer has no per-line amount in the checkout currency, and `summary.digitalSubtotal` / `physicalSubtotal` are in the line currency too. | The app expresses each line in the checkout currency using `checkout.fxSnapshots[]` (the rates the server froze on that checkout, same rounding as the API). The charged amounts are never recomputed. Risk: if the server rounds differently, a line can differ by 1 unit from the server's own subtotal. | High |
| B2 | `GET /api/checkout/getShippingZones` | Zone prices (`shippingPrice`) are always **PKR**, with no currency field and no converted amount. In a USD checkout the zone list cannot show a price in the right currency. | PKR checkout: shows the zone price. USD checkout: shows an approximate "≈ $" figure from the display rates; the exact fee comes back from `addShippingInCheckout` / `create-checkout` once a zone is chosen. | Medium |
| B3 | `GET /api/orders/seller-orders/:storeId` and `.../my` (list) | The list rows carry `itemCount` but **not** `items[].quantity`, `giftMessage`, `tracking`, or the buyer phone. The single-order endpoint `GET orders/seller-orders/:storeId/:orderId` has them. | The list shows "x1" for an order of quantity 2; the detail screen reads the single-order endpoint and is correct. | Medium |
| B4 | `GET /api/cart/unified` and `GET /api/cart/get-cart` | Two different shapes: `unified` has `displayCurrency`, `displayUnitPrice`, `grandTotal`; `get-cart` (per store) has `totalPrice`, `currency` in the line currency and no display fields. `add-to-cart` / `update-cart-quantity` answers carry no total. | The app reads only `unified` and treats an answer with total 0 as "no total" (shows "Estimated subtotal"). | Low |
| B5 | `GET /api/cart/unified` | The totals are in the buyer's **account** `currencyPreference` only. A guest has no display total at all; the device shows the line prices it has. | Signed-in: server display prices. Guest: line prices in their own currency. The app also now makes its display currency follow the account currency after login. | Low |
| B6 | `PUT /api/users/profile` (currencyPreference) | Changing the display currency in the app saves it on the server, which changes how **checkout and cart are priced** at once. There is no separate "display only" preference, so a buyer who only wants to browse in USD also changes the charge currency. | The app keeps one currency choice and documents that it also sets the charge currency. | Medium |

## Seller screens

| # | Endpoint | Missing field or check | What the app does today | Priority |
|---|---|---|---|---|
| B7 | `POST /api/ai-studio/seo-booster/generate` | **No plan check.** The other AI tools answer 403 on a plan that lacks them; SEO Booster never does. | The "plan locked" card for SEO Booster is built and tested but cannot be triggered live. | Medium |
| B8 | `GET /api/ai-studio/credits` (hub) | Only `lastResetAt`; no **next reset date**. | Shows "Last reset 1 Dec". | Low |
| B9 | `GET /api/ai-studio/generations` | No **status filter** (done / failed / running). | Filter chips by tool only. | Low |
| B10 | AI Studio price optimizer answer | No **current price** of the product and no range for a marker. | Shows suggested price, range and sample size as numbers; no range bar. | Low |
| B11 | AI Studio worksheet builder | DTO has no **difficulty**; no endpoint for a PDF or "save as draft product". | Free-text subject, grade, topics, count, answer key. | Medium |
| B12 | AI Studio SEO booster answer | Returns title, tags, notes; no **meta title / meta description**. | Shows what the API returns. | Low |
| B13 | AI Studio email campaigns | No **send** endpoint and no audience list. | Draft only. | Medium |
| B14 | AI Studio image enhancer | Runs in the background but sends **no notification** when finished. | Polls every 2 s while the screen is open; the result is saved in History. | Low |
| B15 | AI Studio `accept` | `edits` is for text only, not per field. | One "Use This" per generation. | Low |
| B16 | Seller inventory list | No **status filter**, **sort**, or **CSV export**. | Plain list with search. | Low |
| B17 | Coupons (`marketing`) | No fields for **scope, first-order only, per-customer limit, visibility**. | Code, type, value, minimum, usage limit, expiry only. | Low |
| B18 | Store profile / onboarding | No **tagline, highlights, educator profile**; onboarding has no **plan and payment step** or saved draft. | 4-step onboarding; single Save on the profile. | Low |
| B19 | Seller analytics | No **visits and conversion**, **free-to-paid** or **store health** data. | Overview, Products, Customers, Inventory tabs only. | Low |
| B20 | Notification preferences | No **Payouts** or **Earnings** topics. | Orders, messages, promotions, loyalty, plan & billing. | Low |
| B21 | Seller security | No **sessions list**, **2-step sign-in** or "last sign-in". | Change password only. | Medium |
| B22 | Product DTO | No class **board** field. | Subcategory and class range only. | Low |
| B23 | Seller promotions cancel | **Pro-rata refund amount** not in the answer. | No refund note. | Low |

## Auth, sessions and account

| # | Endpoint | Missing field or check | What the app does today | Priority |
|---|---|---|---|---|
| B24 | `children`, `courses/mine`, `premium/me` | Buyer-only routes answer **403** to a seller token. This is correct on the server, but the buyer shell used to call them after a seller login. | Fixed in the app (session 12: no buyer calls in a seller session). Listed so the server logs are not read as a bug. | Resolved |
| B25 | `GET /api/onboarding-slides` | With **no slides** the app skips onboarding on first launch (by design). A fresh environment shows no onboarding until an admin adds slides. | Documented for testers. | Low |
| B26 | `/api/seller/manual-payments/*` | Routes still **registered** but answer 410. | The app never calls them (guarded by a test). | Low |

## Deep links and notifications

| # | Endpoint / asset | Missing field or check | What the app does today | Priority |
|---|---|---|---|---|
| B27 | `https://edudeen.com/.well-known/assetlinks.json` and `apple-app-site-association` | Files must be **hosted** with the release signing SHA-256 / Apple team id. Not verified because they are not hosted yet. | App Links and Universal Links are declared in the app; they will not verify until the files are live. | High (before launch) |
| B28 | Notification `data.link` | The backend sends links such as `/account/orders/:id` and `/store/:storeId/orders`; there is no link for a **seller order detail**, so the app looks the order up in the recent-orders list (50 rows). | An older order may fall back to the orders list. | Low |
| B29 | Bundles, curated picks, learning paths | Public endpoints return **empty lists** locally, so those links could not be opened against real data. | Screens built and tested with fixtures. | Low |

## Where each item is documented
- Design-level gaps (HTML features the app does not have): `docs/DESIGN_GAPS.md`.
- Differences between the written docs and the live API: `docs/DOCS_ERRATA.md`.
