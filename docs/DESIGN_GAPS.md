# Design gaps: HTML features the app does not have today

The HTML prototype (`docs/design/Edudeen_Luxe_UI.html`) shows more than the app
does. The redesign sessions restyle what exists and do not add features, so
these are left out and marked **post-release**. "Backend" says whether the API
already has an endpoint (checked read-only in the local `edudeen_api`), so you
can tell a screen-only task from one that needs API work.

| HTML feature | HTML id | In the app today | Backend endpoint | Status |
|---|---|---|---|---|
| 6-step Add product wizard with a review step and missing-field links | s-add | No. The app has 2 steps (Type, Details). | Not needed (client flow). | post-release |
| Add product autosave and restore | s-add | No. | Not needed (local draft); drafts already save via the normal create call. | post-release |
| Photo reorder by drag, per-photo upload progress, parallel upload, retry | s-add, s-edit | No. One picture at a time, no reorder. The limit is now 20 (API limit). | Images are plain URLs in the product body; upload endpoint exists. | post-release |
| Category cascade, class board, in the product form | s-add | Partly: subcategory picker and class range exist; no board field. | Category tree exists; `board` is not on the product DTO I read. | post-release |
| Duplicate on the Edit screen | s-edit | Only in the product row menu ("Duplicate as draft"). | Yes: `POST products/duplicate/:productId`. | post-release (screen-only) |
| Visibility toggle (active / inactive) on Edit | s-edit | Only as Activate / Deactivate in the row menu and the bulk bar. | Yes: `PATCH products/bulk-status`. | post-release (screen-only) |
| View on store (open the public product page) | s-products | No. | No endpoint needed: the public product page already exists (link only). | post-release (screen-only) |
| Delete from the product row menu | s-products | Only on the Edit screen (danger zone). | Yes: the delete call the Edit screen already uses. | post-release (screen-only) |
| Bulk change price | s-products | No. | Yes: `PATCH products/bulk-price`. | post-release (screen-only) |
| Inventory stat cards as filters | s-inventory | No. The cards only show counts. | Not confirmed: the inventory list takes a search; a status filter needs checking. | post-release |
| Inventory sort | s-inventory | No. | Not confirmed (same call). | post-release |
| Inventory CSV export | s-inventory | No. | Not found for inventory (customers and activity log have exports). | post-release (needs API) |
| Customers (masked contacts, notes) | s-customers | No screen. | Yes: `GET store/:storeId/customers` and `.../customers/export`, read-only, contacts masked. | post-release (screen-only) |
| Reviews of the store | s-reviews | No seller screen. | Yes: `GET rating/store/:storeId/reviews`. | post-release (screen-only) |
| Questions on listings (answer, hide) | s-reviews | No seller screen. | Yes: `api/product-questions` (list for seller, answer, hide). | post-release (screen-only) |
| Payout method as its own screen | s-payout | Inside Finance only. | Yes: `finance/:storeId/payout-methods`. | see session 6 notes in `DESIGN_ROLLOUT.md` |
| Promotions: product picker, placement preview, cancel with pro-rata refund note | s-promo-new, s-promo-detail | No. Create has placement, dates, creative, CTA only; detail has no refund note. | Promotions API exists (price preview, cancel). Refund amount not confirmed. | post-release |
| Platform sales: either/or conflict dialog with Premium, earnings figures per campaign | s-sales | Only a note and a "In Premium" hint in the picker. | Fee estimate endpoint exists (`finance/:storeId/fee-estimate`). | post-release (screen-only) |
| Coupons: scope, first-order only, per-customer limit, visibility | s-coupons | No. Code, type, value (max 100%), minimum, usage limit, expiry only. | Not confirmed for the extra fields. | post-release |
| Loyalty: "switches off automatically" note | s-loyalty | No. (The plan-locked card on a 403 is built.) | Plan gate exists for enabling the program. | post-release |
| Plan & billing: choose / upgrade / downgrade, buy credits, 3DS, yearly price | s-plan | Hidden while digital purchases are off (read-only status and usage). | Yes (platform-plans, add-ons, invoices). | follows the digital-purchases switch |
| Plan expired: shown only when the plan has lapsed; not reachable from a menu | s-expired | Yes, route exists; opened by the plan check. | Yes. | built, not captured live |
| Plan locked card: "Upgrade plan" button | s-plan, s-loyalty, s-analytics | The locked card shows the server message only. The button appears only while digital purchases are on (release config is off). | Yes (platform-plans). | follows the digital-purchases switch |
| (Done in session 9) Plan & billing: Compare plans, Add-ons sheet, plan-change sheet are now Luxe. Buy credits and 3DS: the app has no such screens (add-on purchase uses the confirm dialog; there is no card form). Old note: Choose / upgrade / buy credits / 3DS used the pre-Luxe style (flat blue buttons, Inter headings) | s-plan | Built, hidden in release; captured only with a local override. | Yes. | post-release (restyle when digital purchases go live) |
| Coupons campaigns: plan-locked card | s-coupons | No. The server answers 200 (empty list) on every plan, so there is no 403 to show. | Confirmed locally: 200 on Free and Pro. | not needed |
| Coupon percent cap 90 | s-coupons | App allows up to 100, the same as the server (`marketing.service.ts`). | The server also rejects a fixed discount above the minimum order and an expiry in the past. | matches the server |
| Store profile: draft vs publish bar, tagline, educator profile, highlights, preview | s-store-profile | No. The app edits name, description, category, product types, logo and cover with one Save. | Not confirmed for tagline, highlights, educator profile. | post-release |
| Store banners: link only to a store collection picker with search, drag to reorder | s-banners | Link target is a product or collection list; order is a number field. | Yes (banners API). | post-release |
| SEO: audit, redirects | s-seo | No. The app has overview (completeness, store meta, checklist) and Product SEO (edit, bulk template, CSV). | Yes: audit and redirects are plan-gated (403). | post-release |
| Analytics: Visits and conversion, Free to paid, Store health tabs | s-analytics | No. The app has Overview, Products, Customers and Inventory. | Not confirmed for visits / free-to-paid; store health not found. | post-release |
| Settings: separate Store settings tabs and per-package COD | s-settings | One scrolling form; per-package COD is a separate screen. | Yes. | post-release |
| Onboarding: plan and payment step (free trial skips the card), saved draft | s-onboard | No. The app has 4 steps: store info, seller type, what you sell, go live. | Docs describe a plan and payment step and a saved draft. | post-release |
| Store picker: "no store" empty state | s-stores | No separate screen: 0 stores go straight to onboarding, 1 store goes straight to the Dashboard. The picker shows only for 2 or more stores (legacy). | One store per seller (409 on a second). | not needed |
| Edit profile: photo saves immediately, phone verification | s-edit-profile | The photo is chosen and saved together with the name and phone on Save. There is no phone verification in this screen. | Yes (phone-verification module exists). | post-release |
| Password & security: sessions list, 2-step sign-in, "last sign-in" | s-password | No. Only change password. The old hard-coded "Last sign-in" line was fake data and is removed. | Not confirmed. | post-release |
| Notification preferences: Payouts and Earnings topics | s-notif-prefs | No. Topics are orders, messages, promotions, loyalty and plan & billing. There is no WhatsApp or SMS channel (correct). | Topic list not confirmed for payouts / earnings. | post-release |
| Seller notifications list | s-notifs | The bell opens the shared notifications list (the buyer screen). There is no separate seller list. | Yes (notifications API). | post-release |
| Course builder: certificate signature drawing | s-course | Upload only (signature, stamp, watermark images). No drawing pad. | Images must be uploaded through Edudeen. | post-release |
| Activity log: per-category colours | s-activity | All categories use the theme colour; security alerts use the error colour. | n/a | by design |
| AI Studio: per-card "Use" next to each output card | ai-detail, ai-listing, ai-seo | One "Use This" per generation (marks it accepted, optionally applies it to the product). Copy is per card. | `accept` takes `edits` for text, not per field. | post-release |
| AI Studio: Regenerate on the generation detail | ai-detail | Only on the tool screens (right after generating). | Yes: every generate route takes `regenerateFromId`. | post-release (screen-only) |
| AI Studio: product card with cover at the top of Listing / Price / SEO | ai-listing, ai-price, ai-seo | A product picker by name (optional on Listing, needed on Price / SEO from a product). | n/a | post-release |
| AI Studio: price range bar with "You: Rs X" marker | ai-price | Suggested price, range and sample size as numbers. The answer carries no current price and the device does not work out money. | Not in the answer. | post-release (needs API) |
| AI Studio: Worksheet class / subject pickers, difficulty, preview, PDF, "Save as draft product" | ai-worksheet | Free-text subject, grade, topics, question count, answer key switch. No difficulty, PDF or draft product. | The DTO has no difficulty; no file endpoint found. | post-release (needs API) |
| AI Studio: SEO meta title and meta description | ai-seo | Optimized title, tags and ranking notes (what the API returns). | The API returns title, tags, notes. | post-release (needs API) |
| AI Studio: Email audience chips, Edit, "Send to N people" | ai-email | Draft only: goal, tone, featured products. | No send endpoint in `ai-studio`. | post-release (needs API) |
| AI Studio: Image enhancer runs in the background and notifies when ready | ai-image | The app polls every 2 s while the screen is open. If the seller leaves, the result is saved in History when it finishes; there is no notification. | The API sends none. | post-release (needs API) |
| AI Studio: next reset date on the credits card | ai-hub | "Last reset 1 Dec" (the server sends `lastResetAt` only). | No next-reset field. | post-release (needs API) |
| AI Studio: History status filter (done / failed / running) | ai-history | Tool filter chips only. | `generations` has no status filter. | post-release (needs API) |
| AI Studio: plan-locked and AI-off known up front | ai-hub | Reactive: the tool screen shows the locked / AI-off card after the server answers 403. Asking first would add an API call. SEO Booster is not plan-gated by the API's generate route, so SEO shows no locked card in practice. | Entitlements summary and the AI feature map exist. | post-release |

| After a seller signs in the app also calls buyer-only endpoints (`children`, `courses/mine`, `premium/me`) and gets 403 | s-dash | Yes: three 403s in the log right after seller login (nothing is shown to the seller). | Correct on the server (buyer-only). | post-release (app behaviour, left as is by the "no API change" rule) |
| Promotions analytics chart keeps its palette-validated blue | s-promo-detail | Yes. | n/a | by design |
| AI Studio: SEO Booster cannot be plan-locked live | ai-seo | Built and tested; the API has no plan check on SEO generate. | Missing gate on `seo-booster/generate`. | needs API |
| Seller order detail: status timeline and tracking block | s-order | No timeline; a shipped order shows no carrier or tracking number even when the package has them. | The list answer has no tracking fields; the package does. | post-release (needs API for tracking) |
| Seller order detail: copy order number | s-order | No copy action. | n/a | post-release (screen-only) |
| Seller order detail: gift note and buyer phone | s-order | The row exists but the seller order list never sends `giftMessage` or the buyer phone, so it never shows. | `GET orders/seller-orders` omits both (the print routes send `giftMessage`). | post-release (needs API) |
| Seller order detail: item quantity | s-order | Shows x1 for a 2-item line because the list answer sends `itemCount` and no per-item quantity. | List answer lacks per-item rows. | post-release (needs API) |
| Mark as Paid has no confirm step | s-order | One tap sends the request. The server refuses it before shipping (400) and the screen shows nothing visible. | Server refuses correctly. | post-release (behaviour change) |
Everything listed here keeps its current behaviour; nothing was removed.
