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
| role | (new: choose Buyer/Seller before signup; today `welcome` = seller-only landing, restyled; chooser itself waits for a product decision) | TODO |
| login | `login` (+ `auth_tabs`) | DONE |
| signup | `signup` | DONE |
| otp | `otp` | DONE |
| forgot / reset | `forget_password`, `reset_password`, `new_password` | DONE |
| maint | `maintenance` | DONE |

## Buyer
| HTML id | Flutter module | Status |
|---|---|---|
| b-home | `home` | TODO |
| b-browse / b-filters | `search`, `category`, `sub_category` | TODO |
| b-product | `product_details` | TODO |
| b-store | `storefront` | TODO |
| b-cart | `cart` | TODO |
| b-checkout / b-success | `checkout`, `payment`, `manual_transfer` | TODO |
| b-orders / b-order | `myorders`, `ordertracker` | TODO |
| b-return | `refund_request` | TODO |
| b-library | `library` | TODO |
| b-player / b-cert | course player + certificate screens | TODO |
| b-account / b-settings | `profile`, `settings`, `edit_profile`, `change_password` | TODO |
| b-wishlist | `wishlist` | TODO |
| b-premium | premium screens | TODO |
| b-children | children screens | TODO |
| b-notifs | `notifications`, `notification_preferences` | TODO |
| b-chat | `support_chat` | TODO |
| b-addresses | `address`, `map_picker` | TODO |
| b-review | reviews screens | TODO |
| b-delete | delete-account dialog in `profile` | TODO |

## Seller (English only)
| HTML id | Flutter module | Status |
|---|---|---|
| s-dash | `seller_home` | TODO |
| s-orders / s-order | `seller_orders` | TODO |
| s-products / s-add | `seller_products`, `add_seller_product`, `edit_seller_product` | TODO |
| s-analytics | `seller_analytics` | TODO |
| s-more | `seller_settings` (menu) | TODO |
| s-inventory | inventory screens | TODO |
| s-returns | `seller_returns` | TODO |
| s-finance | `seller_finance` | TODO |
| s-messages | `seller_messages` | TODO |
| s-students / s-course | course builder + students | TODO |
| s-sales | platform sales / offers | TODO |
| s-plan / s-expired | `seller_platform_plans`, plan-expired screen | TODO |
| s-settings | store settings, shipping | TODO |
| s-notifs | `seller_notifications` | TODO |

Suggested order: Auth → Buyer Home/Product/Cart/Checkout → Library/Player →
Account → remaining buyer → Seller Dashboard/Orders/Products → rest.
