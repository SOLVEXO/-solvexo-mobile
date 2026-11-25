import 'package:book_store_app/app/components/app_search_field.dart';
import 'package:book_store_app/app/components/buyer_states.dart';
import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/components/skeleton.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/app/components/custom_refresh_wrapper.dart';
import 'package:book_store_app/app/components/svg_icon.dart';
import 'package:book_store_app/app/modules/home/widgets/product_card.dart';
import 'package:book_store_app/app/modules/trending_products/controllers/trending_products_controller.dart';
import 'package:book_store_app/config/resources/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// "See All" destination for Home's "Trending near you" section — same
/// product feed (newest-first, no category filter), plus a real server-side
/// paginated search box on top, visually matching `HomeSearchBar`.
class TrendingProductsView extends StatelessWidget {
  TrendingProductsView({super.key});
  final TrendingProductsController c = Get.put(TrendingProductsController());

  static const double _gridHPad = 20;
  static const double _crossGap = 14;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: CustomAppBarTwo(title: 'Trending near you'.tr),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 12),
            child: _SearchBar(controller: c),
          ),
          Expanded(
            child: Obx(() {
              if (c.isLoading.value) {
                return GridView.builder(
                  key: const Key('buyerSkeleton'),
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 6,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: 0.62),
                  itemBuilder: (_, __) => const Skeleton(height: 240, width: double.infinity, cornerRadius: 22),
                );
              }

              if (c.products.isEmpty) {
                return _EmptyState(hasQuery: c.searchQuery.value.isNotEmpty);
              }

              return CustomRefreshWrapper(
                onRefresh: () => c.fetchProducts(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 28),
                  child: Column(
                    children: [
                      const SizedBox(height: 4),
                      _ProductGrid(controller: c),
                      const SizedBox(height: 16),
                      if (c.totalCount.value > 0)
                        Text(
                          '${'Showing'.tr} ${c.products.length} ${'of'.tr} ${c.totalCount.value} ${'products'.tr}',
                          style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                        ),
                      const SizedBox(height: 12),
                      if (c.hasMore.value)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: LuxeButton(
                            label: 'Load More'.tr,
                            style: LuxeButtonStyle.ghost,
                            onPressed: c.isFetchingMore.value ? null : c.loadMoreProducts,
                          ),
                        )
                      else
                        Text("You've reached the end".tr, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ─── Search bar — visually matches HomeSearchBar exactly ────────────────────

class _SearchBar extends StatelessWidget {
  final TrendingProductsController controller;
  const _SearchBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => AppSearchField(
        controller: controller.searchTextCtrl,
        onChanged: controller.onSearchChanged,
        staticHint: 'Search products…'.tr,
        suffixIcon: controller.searchQuery.value.isNotEmpty
            ? GestureDetector(
                onTap: controller.clearSearch,
                child: SvgIcon(
                  assetName: AppIcons.cross,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              )
            : null,
      ),
    );
  }
}

// ─── Product grid — same responsive column/cell logic as Home's ProductsGrid ─

class _ProductGrid extends StatelessWidget {
  final TrendingProductsController controller;
  const _ProductGrid({required this.controller});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double totalWidth = constraints.maxWidth;

        int cols = 2;
        if (totalWidth >= 600) cols = 3;
        if (totalWidth >= 900) cols = 4;

        final double gridWidth =
            totalWidth - TrendingProductsView._gridHPad * 2;
        final double cellWidth =
            (gridWidth - TrendingProductsView._crossGap * (cols - 1)) / cols;
        final double cellHeight = cellWidth * 1.68;

        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: TrendingProductsView._gridHPad,
          ),
          child: Obx(
            () => GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.products.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                mainAxisSpacing: 14,
                crossAxisSpacing: TrendingProductsView._crossGap,
                mainAxisExtent: cellHeight,
              ),
              itemBuilder: (_, i) =>
                  ProductCard(product: controller.products[i], index: i),
            ),
          ),
        );
      },
    );
  }
}

// ─── Empty state — same visual language as Home's ───────────────────────────

class _EmptyState extends StatelessWidget {
  final bool hasQuery;
  const _EmptyState({required this.hasQuery});

  @override
  Widget build(BuildContext context) => BuyerEmpty(
        icon: hasQuery ? Icons.search_off_rounded : Icons.local_mall_outlined,
        title: 'No products found'.tr,
        body: (hasQuery ? 'Try a different search term' : 'Check back soon for new arrivals').tr,
      );
}
