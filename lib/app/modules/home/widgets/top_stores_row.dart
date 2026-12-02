import 'package:book_store_app/app/components/common_image_view.dart';
import 'package:book_store_app/app/data/models/storefront/store_list_item_model.dart';
import 'package:book_store_app/app/modules/category/controllers/category_controller.dart';
import 'package:book_store_app/app/modules/home/controllers/home_controller.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

/// Home's "Top Stores" row — sorted by rating then followers (see
/// `StoreService.getTopStores`). Structurally mirrors `CategoriesGrid`: owns
/// its own loading/empty rendering so `HomeView` doesn't have to branch.
class TopStoresRow extends StatelessWidget {
  TopStoresRow({super.key});

  static const double _cardWidth = 132;
  // Tight to the card's actual content (avatar + 3 text lines + padding) —
  // was 158, which left ~25px of dead space under every card.
  static const double _baseRowHeight = 136;

  /// Follows the text scale and the taller Urdu line height so large text
  /// never overflows the card.
  static double _rowHeightFor(BuildContext context) =>
      (_baseRowHeight + (Get.locale?.languageCode == 'ur' ? 16 : 0)) * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);

  final HomeController controller = Get.find();
  final CategoryController categoryController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Same combined flag Banner/Products gate on in HomeView, so every
      // section's shimmer appears and disappears together on load + refresh
      // instead of each section popping in independently.
      final isLoading =
          controller.isLoading.value || categoryController.isLoading.value;
      if (isLoading) {
        return const _TopStoresShimmer();
      }

      final stores = controller.topStores;
      if (stores.isEmpty) return const SizedBox.shrink();

      return SizedBox(
        height: _rowHeightFor(context),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
          itemCount: stores.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, i) => _TopStoreCard(store: stores[i]),
        ),
      );
    });
  }
}

class _TopStoreCard extends StatelessWidget {
  final StoreListItemModel store;
  const _TopStoreCard({required this.store});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final muted = TextStyle(fontSize: 12, color: cs.onSurfaceVariant);
    final initial = store.name.trim().isEmpty ? '?' : store.name.trim().characters.first.toUpperCase();
    return Semantics(
      button: true,
      label: store.name,
      child: GestureDetector(
        onTap: () => Get.toNamed(Routes.sellerStorefront, arguments: {'slug': store.slug}),
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: TopStoresRow._cardWidth,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: cs.outlineVariant.withValues(alpha: .7)),
            boxShadow: Luxe.shadowSoft(false),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(gradient: Luxe.goldGradient, borderRadius: BorderRadius.circular(14)),
                    clipBehavior: Clip.antiAlias,
                    alignment: Alignment.center,
                    child: (store.logo ?? '').isNotEmpty
                        ? CommonImageView(url: store.logo, width: 44, height: 44, fit: BoxFit.cover)
                        : Text(initial, style: const TextStyle(fontFamily: Luxe.serif, fontSize: 18, fontWeight: FontWeight.w600, color: Luxe.onGold)),
                  ),
                  if (store.activeCampaign != null)
                    PositionedDirectional(
                      end: -6,
                      top: -6,
                      child: LuxeBadge(store.activeCampaign!.label),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(store.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: cs.onSurface)),
              const SizedBox(height: 2),
              Row(children: [
                const Icon(Icons.star_rounded, size: 14, color: Luxe.gold),
                const SizedBox(width: 3),
                Text(store.averageRating > 0 ? store.averageRating.toStringAsFixed(1) : 'New'.tr, style: muted),
              ]),
              Text('${store.followersCount} ${'followers'.tr}', maxLines: 1, overflow: TextOverflow.ellipsis, style: muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mirrors `CategoriesGrid`'s `_CategoriesRailShimmer` technique — individual
/// bone shapes (circle + text lines) matching the real card's layout, rather
/// than one flat block, so the shimmer's proportions match the loaded card.
class _TopStoresShimmer extends StatelessWidget {
  const _TopStoresShimmer();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      height: TopStoresRow._rowHeightFor(context),
      child: ListView.separated(
        key: const Key('buyerSkeleton'),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
        itemCount: 4,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, __) => Shimmer.fromColors(
          baseColor: cs.outlineVariant.withValues(alpha: .5),
          highlightColor: cs.outlineVariant.withValues(alpha: .9),
          child: Container(
            width: TopStoresRow._cardWidth,
            decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(22)),
          ),
        ),
      ),
    );
  }
}
