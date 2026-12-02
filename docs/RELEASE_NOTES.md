# Release notes: the Luxe redesign

Plain-English summary of what changed in the app on the `design-luxe` branch.
No new buying features were added; this release is a new look, much better
behaviour at large text sizes and in Urdu, and a long list of fixes found while
testing.

## What buyers see

- **A new look everywhere.** Navy and gold, a floating tab bar (Home, Browse,
  Cart, Library, Account), serif headings, rounded cards. Every buyer screen
  was restyled: Home, Browse, product pages, Cart, Checkout, My orders, Library,
  Account, Premium, Wishlist, notifications, help and more.
- **One currency on a screen.** Cart and checkout used to mix rupees and
  dollars (a line in Rs next to a total in $). Now the lines, delivery and the
  total all use the same currency, taken from the server. When your display
  currency differs from the currency you are charged in, checkout adds an
  "Approx. Rs X in your currency" line.
- **Cash on delivery is clearer.** After placing an order the success screen
  shows each package, whether it is paid, and "Pay Rs X on delivery".
- **Payment buttons never get cut off.** With three buttons (Cash on Delivery,
  Pay Online, Bank Transfer) they stack; two stack at large text.
- **Urdu and large text.** All buyer screens were checked in Urdu (right to
  left, Nastaliq font) at normal, 1.3x and narrow (360 pt) widths. Places that
  overflowed (cart row, get-notified page, checkout) were fixed.
- **No more blank or crashing pages from broken links.** Pages that need
  information from the previous screen (refund request, FAQ answer, new
  password, seller order, edit product, AI result) now show "We can't open this
  page" with a Back button if that information is missing.
- **Back button.** Back on any tab other than the first goes to the first tab
  (Home for buyers, Dashboard for sellers) before it leaves the app.
- **Safer sign-out.** After a seller signs out, the login form opens in Buyer
  mode again. Signing in and out repeatedly (buyer and seller) no longer
  crashes.

## What sellers see (seller screens stay in English)

- **A matching new look** for the whole seller app: Dashboard, Orders,
  Products (and Add/Edit), Inventory, Analytics, Finance, Coupons, Loyalty,
  Promotions, Platform sales, SEO, Store banners, Store settings, Shipping,
  Course builder, Students, Returns, Activity log, Messages, Settings.
- **Order detail, finished.** Copy the order number with one tap, see a status
  timeline (placed, processing, shipped, delivered), the courier and tracking
  number with a "Track parcel" link (web links only), the gift note and the real
  quantity. Mark as Paid now asks first: "Mark Rs X as received for this
  package?"
- **Right currency.** An order placed in rupees now shows rupees in the seller
  orders list and on the dashboard, not the store's dollar currency.
- **AI Studio.** Listing writer, SEO booster, email campaigns, worksheet builder,
  price optimizer and image enhancer, with credits, history, and clear
  "locked on your plan" and "out of credits" states.

## Under the hood (for testers)

- Text is capped between 0.9x and 1.3x everywhere; the tab-bar labels are
  capped at 1.15x so they never push outside the bar.
- Every literal font size under 12 was raised to 12.
- A guest, a buyer and a seller session no longer call each other's endpoints.
- Debug and profile builds can no longer fall back to the production server
  when no server address is given; they use the local server. Release builds
  use `https://api.edudeen.com`.
- Android 14 predictive back is switched on.
- Digital purchases (courses, files, plans, add-ons, Premium) remain switched
  **off** for this first store release: those items show "This item isn't
  available for purchase in the app yet." Only physical products can be bought.

## Known limits (see `docs/BACKEND_GAPS.md` and `docs/DESIGN_GAPS.md`)

- The seller orders list shows "x1" for any order; the detail screen shows the
  real quantity (the list endpoint does not send it).
- Some seller extras from the design (customers screen, store reviews,
  bulk price change, AI Studio email sending) are not built yet.
- Deep links (`edudeen.com/...`) open the app only after the verification files
  are hosted on the website with the release signing key.
