import 'package:book_store_app/app/base_view/base_view_screen.dart';
import 'package:book_store_app/app/components/cart_icon_with_count.dart';
import 'package:book_store_app/app/components/custom_bread_crumbs.dart';
import 'package:book_store_app/app/components/common_image_view.dart';
import 'package:book_store_app/app/components/custom_text.dart';
import 'package:book_store_app/app/modules/cart/widgets/wishlist_icon_count.dart';
import 'package:book_store_app/app/modules/home/widgets/icon_badge.dart';
import 'package:book_store_app/app/modules/sub_category/controller/sub_category_controller.dart';
import 'package:book_store_app/app/modules/sub_category/widgets/floating_item_row.dart';
import 'package:book_store_app/app/modules/home/widgets/banner_carousel.dart';
import 'package:book_store_app/app/modules/home/widgets/product_card.dart';
import 'package:book_store_app/config/resources/app_text_styles.dart';
import 'package:book_store_app/core/theme/base_animations.dart';
import 'package:book_store_app/core/theme/base_spacing.dart';
import 'package:book_store_app/utils/app_font_size.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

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
          padding: EdgeInsets.symmetric(horizontal: BaseSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: BaseSpacing.xs + 2),

              // ── Breadcrumb ────────────────────────────────────────
              CustomBreadCrumbs(categoryName: c.categoryName),

              SizedBox(height: BaseSpacing.xl - BaseSpacing.xxs),

              // ── Sub-category chips ────────────────────────────────
              _SectionHeader(title: 'Shop by Subcategory'),
              SizedBox(height: BaseSpacing.sm),

              _SubCategoryChips(c: c),
              SizedBox(height: BaseSpacing.xl),

              // ── Products header ───────────────────────────────────
              Row(
                children: [
                  _SectionHeader(title: 'All Products'),
                  const Spacer(),
                  Obx(
                    () => CustomText(
                      text: '${c.products.length} items',
                      color: Get.theme.colorScheme.onSurfaceVariant,
                      fontSize: AppFontSize.tiny,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),

              SizedBox(height: BaseSpacing.sm),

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

// ─── Section Header ────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: Luxe.goldDeep,
            borderRadius: BorderRadius.circular(BaseRadius.xs),
          ),
        ),
        SizedBox(width: BaseSpacing.xs),
        CustomText(
          text: title,
          color: Get.theme.colorScheme.onSurface,
          fontFamily: AppTextStyles.headingFontFamily,
          fontSize: AppFontSize.small,
          fontWeight: FontWeight.w600,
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
        height: 100,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: BaseSpacing.xxs / 2),
          itemCount: items.length,
          separatorBuilder: (_, __) => SizedBox(width: BaseSpacing.sm),
          itemBuilder: (_, i) {
            return Obx(() {
              final chip = items[i];
              final isSelected = c.selectedSubCategoryIndex.value == chip.index;
              return Semantics(
                button: true,
                selected: isSelected,
                label: chip.label,
                child: GestureDetector(
                  onTap: () => c.selectSubCategory(chip.index),
                  child: AnimatedContainer(
                    duration: BaseMotion.normal,
                    width: 72,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Luxe.goldDeep.withOpacity(0.08)
                          : Get.theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(BaseRadius.lg),
                      border: Border.all(
                        color: isSelected
                            ? Luxe.goldDeep
                            : Colors.transparent,
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Get.theme.colorScheme.onSurface.withOpacity(0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Image / icon container
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Luxe.goldDeep.withOpacity(0.12)
                                : Luxe.goldDeep.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(
                              BaseRadius.md - 1,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(
                              BaseRadius.md - 1,
                            ),
                            child:
                                chip.imageUrl != null &&
                                    chip.imageUrl!.isNotEmpty
                                ? CommonImageView(
                                    url: chip.imageUrl,
                                    width: 44,
                                    height: 44,
                                    fit: BoxFit.cover,
                                  )
                                : Icon(
                                    chip.index == 0
                                        ? Icons.grid_view_rounded
                                        : Icons.category_rounded,
                                    color: Luxe.goldDeep,
                                    size: 26,
                                  ),
                          ),
                        ),
                        SizedBox(height: BaseSpacing.xxs + 1),
                        CustomText(
                          text: chip.label,
                          maxLines: 2,
                          overflow: TextOverflow.clip,
                          textAlign: TextAlign.center,
                          color: isSelected
                              ? Luxe.goldDeep
                              : Get.theme.colorScheme.onSurface,
                          fontSize: AppFontSize.tiny,
                          fontWeight: FontWeight.w600,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            });
          },
        ),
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
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 6,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.65,
      ),
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: Get.theme.colorScheme.outlineVariant.withOpacity(0.5),
        highlightColor: Get.theme.colorScheme.outlineVariant.withOpacity(0.9),
        child: Container(
          decoration: BoxDecoration(
            color: Get.theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(BaseRadius.lg),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: BaseSpacing.xxl + BaseSpacing.sm),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Luxe.goldDeep.withOpacity(0.08),
                borderRadius: BorderRadius.circular(BaseRadius.xxl),
              ),
              child: Icon(
                Icons.inventory_2_outlined,
                size: 40,
                color: Luxe.goldDeep,
              ),
            ),
            SizedBox(height: BaseSpacing.xs + 2),
            CustomText(
              text: 'No products found',
              color: Get.theme.colorScheme.onSurface,
              fontSize: AppFontSize.small,
              fontWeight: FontWeight.w600,
            ),
            SizedBox(height: BaseSpacing.xxs + 2),
            CustomText(
              text: 'Try a different subcategory',
              color: Get.theme.colorScheme.onSurfaceVariant,
              fontSize: AppFontSize.tiny,
              fontWeight: FontWeight.w600,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Load More Button ──────────────────────────────────────────────────────

class _LoadMoreButton extends StatelessWidget {
  final SubCategoryController c;
  const _LoadMoreButton({required this.c});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Semantics(
        button: true,
        label: c.isLoadingProducts.value
            ? 'Loading more products'
            : 'Load more products',
        child: GestureDetector(
          onTap: c.isLoadingProducts.value ? null : c.loadMoreProducts,
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 48),
            padding: EdgeInsets.symmetric(vertical: BaseSpacing.xs + 2),
            decoration: BoxDecoration(
              color: Get.theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(BaseRadius.md),
              border: Border.all(color: Luxe.goldDeep, width: 1.5),
            ),
            child: Center(
              child: c.isLoadingProducts.value
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Luxe.goldDeep,
                      ),
                    )
                  : CustomText(
                      text: 'Load More',
                      color: Luxe.goldDeep,
                      fontSize: AppFontSize.small,
                      fontWeight: FontWeight.w600,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
