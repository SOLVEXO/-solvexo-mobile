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

Everything listed here keeps its current behaviour; nothing was removed.
