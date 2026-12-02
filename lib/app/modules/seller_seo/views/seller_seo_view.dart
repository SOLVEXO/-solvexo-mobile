import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/components/custom_refresh_wrapper.dart';
import 'package:book_store_app/app/modules/seller/widgets/plan_locked_card.dart';
import 'package:book_store_app/app/modules/seller/widgets/screen_states.dart';
import 'package:book_store_app/app/modules/seller_seo/controllers/seller_seo_controller.dart';
import 'package:book_store_app/app/modules/seller_seo/widgets/seo_overview_widgets.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SellerSeoView extends GetView<SellerSeoController> {
  const SellerSeoView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBarTwo(title: 'SEO'),
      body: Obx(() {
        if (controller.isLoading.value) return const ListSkeleton(rows: 4, rowHeight: 110);
        final locked = controller.lockedMessage.value;
        if (locked != null) return PlanLockedCard(title: 'SEO tools are not on your plan', message: locked);
        final dashboard = controller.dashboard.value;
        if (controller.loadFailed.value && dashboard == null) {
          return ErrorRetry(message: 'Could not load your SEO overview.', onRetry: controller.refresh);
        }
        return CustomRefreshWrapper(
          onRefresh: controller.refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 48),
            children: [
              if (dashboard != null) ...[SeoCompletenessCard(data: dashboard), const SizedBox(height: 12)],
              SeoStoreMetaCard(controller: controller),
              const SizedBox(height: 12),
              SeoChecklistCard(controller: controller),
              const SizedBox(height: 12),
              LuxeSurface(
                child: SellerSectionRow(
                  icon: Icons.inventory_2_outlined,
                  title: 'Product SEO',
                  subtitle: 'Meta titles, bulk template, CSV export',
                  onTap: () => Get.toNamed(Routes.sellerSeoProducts),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
