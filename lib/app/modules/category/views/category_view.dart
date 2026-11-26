import 'package:book_store_app/app/components/buyer_states.dart';
import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/components/custom_refresh_wrapper.dart';
import 'package:book_store_app/app/components/skeleton.dart';
import 'package:book_store_app/app/modules/category/controllers/category_controller.dart';
import 'package:book_store_app/app/modules/category/models/category_model.dart';
import 'package:book_store_app/app/modules/category/widgets/category_search_bar.dart';
import 'package:book_store_app/app/modules/category/widgets/category_search_list.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Category browser (Luxe): a search field, a chip row of root categories
/// ("All" + each root) and a 2-column grid of category cards (API image or a
/// serif cover when there is none). Tapping a card keeps the old behaviour:
/// straight to SubCategoryView for that category.
class CategoryView extends StatelessWidget {
  const CategoryView({super.key});

  // Guarded — was unconditional `Get.put`, which replaced the shared
  // `CategoryController` singleton (also used by Home's "Browse by
  // Category" section) every time this screen was opened.
  CategoryController get controller {
    if (!Get.isRegistered<CategoryController>()) {
      Get.put(CategoryController(), permanent: true);
    }
    return Get.find<CategoryController>();
  }

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    return Scaffold(
      appBar: CustomAppBarTwo(title: 'Categories'.tr),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CategorySearchBar(controller: controller),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) return const _CategoryShimmer();
              if (controller.searchQuery.value.isNotEmpty) return CategorySearchList(controller: controller);
              if (controller.rootCategories.isEmpty) {
                return BuyerEmpty(icon: Icons.category_outlined, title: 'No categories found'.tr, body: 'Check back later'.tr);
              }
              return _CategoryBody(controller: controller);
            }),
          ),
        ],
      ),
    );
  }
}

class _CategoryBody extends StatelessWidget {
  const _CategoryBody({required this.controller});
  final CategoryController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final parent = controller.railSelection.value;
      final items = parent == null ? controller.rootCategories : parent.children;
      return CustomRefreshWrapper(
        onRefresh: controller.refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _RootChips(controller: controller)),
            SliverToBoxAdapter(
              child: LuxeSectionHeader(
                parent?.name ?? 'All Categories'.tr,
                action: parent == null ? null : 'View all'.tr,
                onAction: parent == null ? null : () => controller.selectCategory(parent),
                padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 20, 12),
              ),
            ),
            if (items.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: BuyerEmpty(
                  icon: Icons.category_outlined,
                  title: 'No subcategories'.tr,
                  action: parent == null
                      ? null
                      : LuxeButton(label: '${'Browse'.tr} ${parent.name}', expand: false, height: 46, onPressed: () => controller.selectCategory(parent)),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 28),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    // Taller at large text so the title/count never clip.
                    mainAxisExtent: 196,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => LuxeRise(order: i > 5 ? 5 : i, child: _CategoryCard(category: items[i], onTap: () => controller.selectCategory(items[i]))),
                    childCount: items.length,
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }
}

class _RootChips extends StatelessWidget {
  const _RootChips({required this.controller});
  final CategoryController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final selected = controller.railSelection.value;
      return SizedBox(
        height: 48,
        child: LuxeEdgeFade(child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsetsDirectional.only(start: 20, end: 40),
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: LuxeChip(label: 'All'.tr, selected: selected == null, onTap: () => controller.selectRail(null)),
            ),
            for (final cat in controller.rootCategories)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: LuxeChip(label: cat.name, selected: selected?.id == cat.id, onTap: () => controller.selectRail(cat)),
              ),
          ],
        )),
      );
    });
  }
}

/// Image (from the API) or serif cover, with the category name and, only when
/// the server sent a real count, "N products".
class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category, required this.onTap});
  final CategoryModel category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final count = category.productCount;
    return Semantics(
      button: true,
      label: category.name,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: cs.outlineVariant.withValues(alpha: .7)),
            boxShadow: Luxe.shadowSoft(false),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: LuxeProductCover(title: category.name, imageUrl: category.image, radius: 16)),
              const SizedBox(height: 8),
              Text(category.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: cs.onSurface)),
              if (count != null && count > 0)
                Text('$count ${(count == 1 ? 'product' : 'products').tr}', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryShimmer extends StatelessWidget {
  const _CategoryShimmer();

  @override
  Widget build(BuildContext context) => GridView.builder(
        key: const Key('buyerSkeleton'),
        padding: const EdgeInsets.all(20),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 6,
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 220, crossAxisSpacing: 14, mainAxisSpacing: 14, mainAxisExtent: 196),
        itemBuilder: (_, __) => const Skeleton(height: 196, width: double.infinity, cornerRadius: 22),
      );
}
