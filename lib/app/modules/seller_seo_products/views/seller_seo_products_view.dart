import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/components/custom_refresh_wrapper.dart';
import 'package:book_store_app/app/modules/seller/widgets/plan_locked_card.dart';
import 'package:book_store_app/app/modules/seller/widgets/screen_states.dart';
import 'package:book_store_app/app/modules/seller_seo_products/controllers/seller_seo_products_controller.dart';
import 'package:book_store_app/app/modules/seller_seo_products/widgets/seo_product_widgets.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SellerSeoProductsView extends GetView<SellerSeoProductsController> {
  const SellerSeoProductsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBarTwo(title: 'Product SEO'),
      body: Obx(() {
        if (controller.isLoading.value) return const ListSkeleton(rows: 5, rowHeight: 76);
        final locked = controller.lockedMessage.value;
        if (locked != null) return PlanLockedCard(title: 'Product SEO is not on your plan', message: locked);
        if (controller.loadFailed.value && controller.products.isEmpty) {
          return ErrorRetry(message: 'Could not load your product SEO.', onRetry: controller.refresh);
        }
        return CustomRefreshWrapper(
          onRefresh: controller.refresh,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Obx(() => LuxeButton(
                            label: 'Bulk template',
                            style: LuxeButtonStyle.ghost,
                            height: 48,
                            loading: controller.isApplyingTemplate.value,
                            onPressed: () => BulkTemplateFormSheet.show(context, controller),
                          )),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Obx(() => LuxeButton(
                            label: 'Export CSV',
                            style: LuxeButtonStyle.ghost,
                            height: 48,
                            loading: controller.isExporting.value,
                            onPressed: controller.exportCsv,
                          )),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Obx(() {
                  if (controller.products.isEmpty) {
                    return const EmptyMessage(icon: Icons.search_rounded, title: 'No products found', body: 'Add a product to manage its search listing here.');
                  }
                  return ListView.separated(
                    controller: controller.scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 48),
                    itemCount: controller.products.length + (controller.hasMore.value ? 1 : 0),
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      if (index >= controller.products.length) {
                        return const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Center(child: CircularProgressIndicator(strokeWidth: 2)));
                      }
                      return SeoProductTile(product: controller.products[index], controller: controller);
                    },
                  );
                }),
              ),
            ],
          ),
        );
      }),
    );
  }
}
