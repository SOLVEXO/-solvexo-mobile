import 'package:book_store_app/app/base_view/base_view_screen.dart';
import 'package:book_store_app/app/components/cart_icon_with_count.dart';
import 'package:book_store_app/app/components/custom_bread_crumbs.dart';
import 'package:book_store_app/app/modules/cart/widgets/wishlist_icon_count.dart';
import 'package:book_store_app/app/modules/home/widgets/icon_badge.dart';
import 'package:book_store_app/app/modules/sub_category/controller/sub_category_controller.dart';
import 'package:book_store_app/app/modules/sub_category/widgets/floating_item_row.dart';
import 'package:book_store_app/app/modules/home/widgets/banner_carousel.dart';
import 'package:book_store_app/app/modules/home/widgets/product_card.dart';
import 'package:book_store_app/core/theme/base_spacing.dart';
import 'package:book_store_app/app/components/buyer_states.dart';
import 'package:book_store_app/app/components/skeleton.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SubCategoryView extends StatelessWidget {
  const SubCategoryView({super.key});

  @override
  Widget build(BuildContext context) {
    // Controller reads arguments itself in onInit — intentionally
    // re-created fresh per navigation, since each subcategory page needs
    // its own state.
    final c = Get.put(SubCategoryController());

    return BaseViewScreen(
      showCustomAppBar: true,
      horizontalPadding: false,
      verticalPadding: false,
      resizeToAvoidBottomInset: true,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: CustomFloatingButton(),
      screenName: c.categoryName,
      actions: [
        IconBadge(
          ischild: true,
          child: CartIconWithCount(color: Luxe.goldDeep, size: 20),
        ),
        SizedBox(width: BaseSpacing.xxs + 3),
        WishlistIconCount(),
      ],
      child: RefreshIndicator(
        color: Luxe.goldDeep,
        onRefresh: c.refresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: _SubCategoryBody(c: c),
        ),
      ),
    );
  }
}

// ─── Body ──────────────────────────────────────────────────────────────────

class _SubCategoryBody extends StatelessWidget {
  final SubCategoryController c;
  const _SubCategoryBody({required this.c});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: BaseSpacing.xs + 2),
        // ── Banner ──────────────────────────────────────────────────
        const BannerCarousel(),

        Padding(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Breadcrumb ────────────────────────────────────────
              CustomBreadCrumbs(categoryName: c.categoryName),

              // ── Sub-category chips (hidden when there are none) ──────
              Obx(() => c.subCategories.isEmpty
                  ? const SizedBox.shrink()
                  : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      LuxeSectionHeader('Shop by Subcategory'.tr, padding: const EdgeInsets.only(top: 14, bottom: 10)),
                      _SubCategoryChips(c: c),
                    ])),

              // ── Products header ───────────────────────────────────
              Obx(() => LuxeSectionHeader(
                    'All Products'.tr,
                    action: '${c.products.length} ${'items'.tr}',
                    padding: const EdgeInsets.only(top: 18, bottom: 12),
                  )),

              // ── Product grid ──────────────────────────────────────
              _ProductGrid(c: c),

              SizedBox(height: BaseSpacing.xxl + BaseSpacing.xxl),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Sub-category chips ─────────────────────────────────────────────────────
class _ChipData {
  final String label;
  final String? imageUrl;
  final int index;

  const _ChipData({
    required this.label,
    required this.imageUrl,
    required this.index,
  });
}

class _SubCategoryChips extends StatelessWidget {
  final SubCategoryController c;
  const _SubCategoryChips({required this.c});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Build chip list: "All" + each sub-category
      final items = <_ChipData>[
        _ChipData(label: 'All', imageUrl: null, index: 0),
        ...c.subCategories.asMap().entries.map(
          (e) => _ChipData(
            label: e.value.name,
            imageUrl: e.value.image,
            index: e.key + 1,
          ),
        ),
      ];

      if (items.length == 1) {
        // No sub-categories — hide the strip
        return const SizedBox.shrink();
      }

      return SizedBox(
        height: 48,
        child: LuxeEdgeFade(child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsetsDirectional.only(end: 36),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) => Obx(() {
            final chip = items[i];
            return LuxeChip(
              label: chip.index == 0 ? 'All'.tr : chip.label,
              selected: c.selectedSubCategoryIndex.value == chip.index,
              onTap: () => c.selectSubCategory(chip.index),
            );
          }),
        )),
      );
    });
  }
}

// ─── Product Grid ──────────────────────────────────────────────────────────

class _ProductGrid extends StatelessWidget {
  final SubCategoryController c;
  const _ProductGrid({required this.c});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (c.isLoadingProducts.value && c.products.isEmpty) {
        return _buildShimmerGrid();
      }

      if (c.products.isEmpty) {
        return _buildEmptyState();
      }

      return Column(
        children: [
          GridView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: c.products.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.60,
            ),
            itemBuilder: (_, i) =>
                ProductCard(product: c.products[i], index: i),
          ),

          // ── Load more button ─────────────────────────────────────
          if (c.hasMoreProducts.value) ...[
            SizedBox(height: BaseSpacing.md),
            _LoadMoreButton(c: c),
          ],
        ],
      );
    });
  }

  Widget _buildShimmerGrid() {
    return GridView.builder(
      key: const Key('buyerSkeleton'),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 6,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: 0.65),
      itemBuilder: (_, __) => const Skeleton(height: 240, width: double.infinity, cornerRadius: 22),
    );
  }

  Widget _buildEmptyState() => Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: BuyerEmpty(icon: Icons.inventory_2_outlined, title: 'No products found'.tr, body: 'Try a different subcategory'.tr),
      );
}

// ─── Load More Button ──────────────────────────────────────────────────────

class _LoadMoreButton extends StatelessWidget {
  final SubCategoryController c;
  const _LoadMoreButton({required this.c});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => LuxeButton(
        label: (c.isLoadingProducts.value ? 'Loading...' : 'Load More').tr,
        style: LuxeButtonStyle.ghost,
        onPressed: c.isLoadingProducts.value ? null : c.loadMoreProducts,
      ),
    );
  }
}
