import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/components/custom_refresh_wrapper.dart';
import 'package:book_store_app/app/components/shimmer/trip_shimmer.dart';
import 'package:book_store_app/app/data/services/currency_controller.dart';
import 'package:book_store_app/app/modules/wishlist/controllers/wishlist_controller.dart';
import 'package:book_store_app/app/modules/wishlist/model/wishlist_model.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/core/base/base_view.dart';
import 'package:book_store_app/core/widgets/base_empty_view.dart';
import 'package:book_store_app/app/modules/retention/views/retention_views.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Wishlist: share bar, a 2-column grid of cover cards and a clear action.
/// Same `WishlistController`/API/business logic as before.
class WishlistView extends BaseView<WishlistController> {
  const WishlistView({super.key});

  // Theme background (ivory in light mode).
  @override
  Color? get backgroundColor => null;

  @override
  PreferredSizeWidget buildAppBar(BuildContext context) {
    return CustomAppBarTwo(
      title: 'Wishlist',
      actions: [
        // Reactive: reflects live wishlist state (the clear action only shows with items).
        Obx(
          () => controller.wishlistItems.isNotEmpty
              ? IconButton(
                  key: const Key('wishlistClear'),
                  tooltip: 'Clear wishlist'.tr,
                  constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                  onPressed: () => controller.showDeleteConfirmation(),
                  icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFDE4560)),
                )
              : const SizedBox(),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  @override
  Future<void> Function()? get onRefresh => controller.refresh;

  @override
  Widget buildBody(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return CustomRefreshWrapper(
      onRefresh: () => controller.refresh(),
      child: Obx(() {
        if (controller.isLoading.value) {
          return const TripShimmer(itemCount: 6);
        }
        if (controller.isEmpty) {
          return BaseEmptyView(
            icon: Icons.favorite_border_rounded,
            title: 'Your wishlist is empty'.tr,
            subtitle: 'Save items you love and come back to them anytime.'.tr,
            actionLabel: 'Explore Products'.tr,
            onAction: () => Get.back(),
          );
        }
        final items = controller.wishlistItems.toList();
        return LayoutBuilder(builder: (context, c) {
          final cols = c.maxWidth >= 600 ? 3 : 2;
          final cell = (c.maxWidth - 40 - 12 * (cols - 1)) / cols;
          return CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Text('My Wishlist'.tr, style: TextStyle(fontFamily: Luxe.serif, fontSize: 28, fontWeight: FontWeight.w700, color: cs.onSurface)),
                      const Spacer(),
                      LuxeBadge('${items.length} ${(items.length == 1 ? 'item' : 'items').tr}'),
                    ]),
                    const SizedBox(height: 12),
                    // Share link + alerts (B6): opens the existing share sheet.
                    Semantics(
                      button: true,
                      label: 'Share your wishlist'.tr,
                      child: GestureDetector(
                        key: const Key('wishlistShareMenu'),
                        onTap: WishlistShareSheet.open,
                        behavior: HitTestBehavior.opaque,
                        child: LuxeSurface(
                          padding: const EdgeInsets.all(14),
                          child: Row(children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(color: Luxe.gold.withValues(alpha: .18), borderRadius: BorderRadius.circular(14)),
                              child: const Icon(Icons.ios_share_rounded, color: Luxe.goldDeep, size: 21),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text('Share your wishlist'.tr, style: TextStyle(fontWeight: FontWeight.w800, color: cs.onSurface)),
                                Text('Share link and price alerts'.tr, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                              ]),
                            ),
                            Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
                          ]),
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 120),
                sliver: SliverGrid.builder(
                  itemCount: items.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, mainAxisSpacing: 12, crossAxisSpacing: 12, mainAxisExtent: cell * 1.68),
                  itemBuilder: (_, i) => _WishlistCard(item: items[i], controller: controller),
                ),
              ),
            ],
          );
        });
      }),
    );
  }
}

// ─── Wishlist Card ─────────────────────────────────────────────────────────

class _WishlistCard extends StatelessWidget {
  final WishlistItem item;
  final WishlistController controller;

  const _WishlistCard({required this.item, required this.controller});

  CurrencyController get _currencyController {
    if (!Get.isRegistered<CurrencyController>()) {
      Get.put(CurrencyController(), permanent: true);
    }
    return Get.find<CurrencyController>();
  }

  @override
  Widget build(BuildContext context) {
    final product = item.product;
    final variant = item.selectedVariant ?? (item.variants.isNotEmpty ? item.variants.first : null);
    final inStock = product.isDigital || (variant?.isInStock ?? true);
    final seller = product.sellerName?.isNotEmpty == true ? product.sellerName! : null;
    return Obx(() {
      // Price is the server's, formatted only (the controller read keeps Obx reactive).
      final price = item.price == 0 ? 'Free'.tr : _currencyController.format(item.price, item.currency);
      return Stack(
        children: [
          Positioned.fill(
            child: LuxeProductCard(
              title: product.name,
              subtitle: seller,
              verified: product.sellerVerified,
              imageUrl: item.displayImage,
              coverStyle: product.coverStyle,
              priceText: price,
              badge: inStock ? null : 'Out of stock'.tr,
              rating: product.averageRating,
              ratingCount: product.totalRatings,
              onTap: () => Get.toNamed(Routes.productDetailsView, arguments: {'productId': product.id}),
            ),
          ),
          // Remove from wishlist (44 px target), top end.
          PositionedDirectional(
            top: 14,
            end: 14,
            child: Semantics(
              button: true,
              label: 'Remove from wishlist'.tr,
              child: GestureDetector(
                onTap: () {
                  final variantId = item.wishlistEntry?.productVariantId ?? (item.variants.isNotEmpty ? item.variants.first.id : '');
                  controller.removeFromWishlist(productVariantId: variantId, wishlistId: item.wishlistId);
                },
                behavior: HitTestBehavior.opaque,
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Center(
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface.withValues(alpha: .92), shape: BoxShape.circle),
                      child: const Icon(Icons.favorite_rounded, size: 18, color: Color(0xFFDE4560)),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }
}
