import 'package:book_store_app/app/components/custom_refresh_wrapper.dart';
import 'package:book_store_app/app/components/custom_text.dart';
import 'package:book_store_app/app/modules/home/widgets/product_card.dart';
import 'package:book_store_app/app/modules/storefront/controllers/seller_storefront_controller.dart';
import 'package:book_store_app/app/modules/storefront/widgets/product_horizontal_section.dart';
import 'package:book_store_app/app/modules/storefront/widgets/store_announcement_bar.dart';
import 'package:book_store_app/app/modules/storefront/widgets/store_banner_carousel.dart';
import 'package:book_store_app/app/modules/storefront/widgets/storefront_filter_bar.dart';
import 'package:book_store_app/app/modules/storefront/widgets/store_reviews_list.dart';
import 'package:book_store_app/app/modules/storefront/widgets/storefront_header.dart';
import 'package:book_store_app/app/modules/storefront/widgets/storefront_shimmer.dart';
import 'package:book_store_app/config/resources/app_colors.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/utils/app_font_size.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SellerStorefrontView extends StatelessWidget {
  SellerStorefrontView({super.key});

  final SellerStorefrontController c = Get.put(SellerStorefrontController());
  final RxInt _tab = 0.obs; // index into the visible tabs: Products, About?, Reviews?

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        if (c.isLoading.value) return const StorefrontShimmer();

        final store = c.store.value;
        if (store == null) return _NotFoundState();
        final hasAbout = store.description != null && store.description!.trim().isNotEmpty;
        // Reviews tab only when the store has reviews (public reviews endpoint).
        final hasReviews = store.reviewCount >= 1 && store.storeId.isNotEmpty;
        final tabs = <String>['Products', if (hasAbout) 'About', if (hasReviews) 'Reviews'];
        final current = tabs[_tab.value.clamp(0, tabs.length - 1)];

        return CustomRefreshWrapper(
          onRefresh: c.refreshData,
          child: CustomScrollView(
            controller: c.scrollController,
            slivers: [
              SliverToBoxAdapter(
                child: StorefrontHeader(store: store, c: c),
              ),
              // Hidden entirely (renders nothing) when the bar isn't
              // currently active/in-window, or once dismissed.
              SliverToBoxAdapter(
                child: c.announcementBarDismissed.value
                    ? const SizedBox.shrink()
                    : StoreAnnouncementBar(
                        announcementBar: store.announcementBar,
                        onDismiss: c.dismissAnnouncementBar,
                      ),
              ),
              // Products / About. About only exists when the store wrote one.
              if (tabs.length > 1)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 20, 0),
                    child: Obx(() => LuxeSegmented(
                          items: [for (final t in tabs) t.tr],
                          index: _tab.value,
                          onChanged: (i) => _tab.value = i,
                        )),
                  ),
                ),
              if (current == 'Reviews')
                SliverToBoxAdapter(child: StoreReviewsList(storeId: store.storeId))
              else if (current == 'About')
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 20, 40),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: .7)),
                      ),
                      child: Text(store.description!, style: TextStyle(fontSize: 14.5, height: 1.6, color: Theme.of(context).colorScheme.onSurface)),
                    ),
                  ),
                )
              else ...[
                const SliverToBoxAdapter(child: SizedBox(height: 18)),
                // Hidden entirely when the store has no active hero banners.
                SliverToBoxAdapter(child: StoreBannerCarousel(banners: c.storeBanners)),
                // Merchandising rows; each hides itself when empty.
                SliverToBoxAdapter(child: ProductHorizontalSection(title: 'Handpicked by the Seller', products: c.pinnedProducts)),
                SliverToBoxAdapter(child: ProductHorizontalSection(title: 'New Arrivals', products: c.newArrivals)),
                SliverToBoxAdapter(child: ProductHorizontalSection(title: 'Best Sellers', products: c.bestSellers)),
                SliverToBoxAdapter(child: ProductHorizontalSection(title: 'Trending Now', products: c.trending)),
                SliverToBoxAdapter(child: StorefrontFilterBar(c: c)),
                const SliverToBoxAdapter(child: SizedBox(height: 18)),
                SliverToBoxAdapter(child: _SectionHeader(c: c)),
                _ProductsSliver(c: c),
              ],
              SliverToBoxAdapter(
                child: Obx(
                  () => c.isLoadingMore.value
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primaryColor,
                              ),
                            ),
                          ),
                        )
                      : const SizedBox(height: 24),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final SellerStorefrontController c;
  const _SectionHeader({required this.c});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (c.isLoadingProducts.value || c.products.isEmpty) {
        return const SizedBox.shrink();
      }
      return Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 4),
        child: Text(
          '${c.totalProducts.value} ${'Products'.tr}',
          style: TextStyle(fontFamily: Luxe.serif, fontSize: 22, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface),
        ),
      );
    });
  }
}

class _ProductsSliver extends StatelessWidget {
  final SellerStorefrontController c;
  const _ProductsSliver({required this.c});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (c.isLoadingProducts.value) {
        return SliverPadding(
          padding: const EdgeInsets.all(15),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.60,
            ),
            delegate: SliverChildBuilderDelegate(
              (_, __) => Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              childCount: 6,
            ),
          ),
        );
      }

      if (c.products.isEmpty) {
        return SliverToBoxAdapter(child: _EmptyState());
      }

      return SliverPadding(
        padding: const EdgeInsets.all(15),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 0.60,
          ),
          delegate: SliverChildBuilderDelegate(
            (_, i) => ProductCard(product: c.products[i], index: i),
            childCount: c.products.length,
          ),
        ),
      );
    });
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 50),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryColor.withOpacity(0.12),
                    AppColors.accentColor.withOpacity(0.06),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.storefront_outlined,
                size: 34,
                color: AppColors.primaryColor,
              ),
            ),
            const SizedBox(height: 14),
            const CustomText(
              text: 'No products yet',
              fontSize: AppFontSize.small2,
              fontWeight: FontWeight.w600,
              color: AppColors.black2,
            ),
            const SizedBox(height: 4),
            const CustomText(
              text: 'This store hasn\'t listed anything for this filter.',
              fontSize: AppFontSize.tiny,
              color: AppColors.grey,
            ),
          ],
        ),
      ),
    );
  }
}

class _NotFoundState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: MediaQuery.of(context).padding.top + 10,
          left: 16,
          child: GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: AppColors.lightGrey3,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 16,
                color: AppColors.black2,
              ),
            ),
          ),
        ),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: AppColors.lightGrey3,
                  borderRadius: BorderRadius.circular(24),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.storefront_outlined,
                  size: 40,
                  color: AppColors.lightGrey2,
                ),
              ),
              const SizedBox(height: 16),
              const CustomText(
                text: 'Store not found',
                fontSize: AppFontSize.medium,
                fontWeight: FontWeight.bold,
                color: AppColors.black2,
              ),
              const SizedBox(height: 4),
              const CustomText(
                text: 'This store may have been removed or is unavailable.',
                fontSize: AppFontSize.verySmall,
                color: AppColors.grey,
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () => Get.back(),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primaryColor, AppColors.accentColor],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const CustomText(
                    text: 'Go Back',
                    fontSize: AppFontSize.verySmall,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
