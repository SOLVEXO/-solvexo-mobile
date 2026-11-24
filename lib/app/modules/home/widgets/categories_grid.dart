import 'package:book_store_app/app/components/common_image_view.dart';
import 'package:book_store_app/app/modules/category/controllers/category_controller.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/config/resources/app_colors.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/theme/base_spacing.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

/// Home's "Browse by Category" rail — flat circular chips (image + label),
/// no card shell/shadow, matching the light, modern marketplace look. Owns
/// its own loading/empty rendering so `HomeView` doesn't have to juggle
/// shimmer-vs-empty-vs-content branching inline.
class CategoriesGrid extends StatelessWidget {
  CategoriesGrid({super.key});


  /// Avatar + gap + two label lines; follows the text scale (and the taller
  /// Urdu line height) so large text never overflows the rail.
  static double _railHeightFor(BuildContext context) =>
      82 + 29 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0) + (Get.locale?.languageCode == 'ur' ? 18 : 0);
  static const double _avatarSize = 68;

  final CategoryController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const _CategoriesRailShimmer();
      }

      // Hide nodes the API says have no products.
      final items = controller.categoryTrees.where((c) => c.productCount == null || c.productCount! > 0).toList();
      if (items.isEmpty) return const SizedBox.shrink();

      return SizedBox(
        height: _railHeightFor(context),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(width: 14),
          itemBuilder: (_, i) {
            final item = items[i];
            return _CategoryChip(
              title: item.name,
              image: item.image,
              onTap: () => Get.toNamed(Routes.categoryView),
            );
          },
        ),
      );
    });
  }
}

class _CategoryChip extends StatelessWidget {
  final String title;
  final String? image;
  final VoidCallback onTap;

  const _CategoryChip({required this.title, required this.image, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: title,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 76,
          child: Column(
            children: [
              // Gold ring around the category image.
              Container(
                width: CategoriesGrid._avatarSize,
                height: CategoriesGrid._avatarSize,
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(shape: BoxShape.circle, gradient: Luxe.goldGradient, boxShadow: Luxe.shadowSoft(false)),
                child: Container(
                  decoration: BoxDecoration(shape: BoxShape.circle, color: cs.surface),
                  padding: const EdgeInsets.all(2),
                  child: ClipOval(
                    child: CommonImageView(url: image, width: CategoriesGrid._avatarSize, height: CategoriesGrid._avatarSize, fit: BoxFit.cover),
                  ),
                ),
              ),
              const SizedBox(height: 7),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, height: 1.2, fontWeight: FontWeight.w700, color: cs.onSurface),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoriesRailShimmer extends StatelessWidget {
  const _CategoriesRailShimmer();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: CategoriesGrid._railHeightFor(context),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: BaseSpacing.md),
        itemCount: 6,
        separatorBuilder: (_, __) => SizedBox(width: BaseSpacing.md),
        itemBuilder: (_, __) => Shimmer.fromColors(
          baseColor: AppColors.lightGrey.withOpacity(0.5),
          highlightColor: AppColors.lightGrey.withOpacity(0.9),
          child: SizedBox(
            width: 68,
            child: Column(
              children: [
                Container(
                  width: CategoriesGrid._avatarSize,
                  height: CategoriesGrid._avatarSize,
                  decoration: const BoxDecoration(color: AppColors.white, shape: BoxShape.circle),
                ),
                SizedBox(height: BaseSpacing.xs),
                Container(height: 10, width: 44, color: AppColors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
