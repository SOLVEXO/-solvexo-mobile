import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/components/custom_refresh_wrapper.dart';
import 'package:book_store_app/app/modules/seller/widgets/plan_locked_card.dart';
import 'package:book_store_app/app/modules/seller/widgets/screen_states.dart';
import 'package:book_store_app/app/modules/seller_promotions/controllers/seller_promotions_controller.dart';
import 'package:book_store_app/app/modules/seller_promotions/views/promotion_create_view.dart';
import 'package:book_store_app/app/modules/seller_promotions/widgets/promotion_analytics_section.dart';
import 'package:book_store_app/app/modules/seller_promotions/widgets/promotion_card.dart';
import 'package:book_store_app/config/app_config.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Seller-facing entry point for paid ad-placement requests: analytics
/// rollup, the store's requests with pay/cancel actions, and the
/// "New Promotion" CTA that pushes [PromotionCreateView].
class SellerPromotionsView extends GetView<SellerPromotionsController> {
  const SellerPromotionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBarTwo(title: 'Promotions'),
      body: Obx(() {
        if (controller.isLoading.value) return const ListSkeleton(rows: 4, rowHeight: 120);
        final locked = controller.lockedMessage.value;
        if (locked != null) return PlanLockedCard(title: 'Promotions are not on your plan', message: locked);
        if (controller.loadFailed.value) {
          return ErrorRetry(message: 'Could not load your promotions.', onRetry: controller.refresh);
        }

        return CustomRefreshWrapper(
          onRefresh: controller.refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 48),
            children: [
              if (AppFeatures.digitalPurchases) ...[
                LuxeButton(label: 'New Promotion', icon: Icons.add_rounded, height: 52, onPressed: () => _openCreate(context)),
                const SizedBox(height: 16),
              ],
              PromotionAnalyticsSection(data: controller.analytics.value),
              const LuxeSectionHeader('Your Requests', padding: EdgeInsets.fromLTRB(4, 20, 4, 10)),
              if (controller.requests.isEmpty)
                const _EmptyState()
              else
                ...controller.requests.map((r) => Padding(padding: const EdgeInsets.only(bottom: 12), child: PromotionCard(request: r, controller: controller))),
            ],
          ),
        );
      }),
    );
  }

  Future<void> _openCreate(BuildContext context) async {
    final created = await Get.to<bool>(() => PromotionCreateView());
    if (created == true) controller.refresh();
  }
}

/// Deliberately gentle copy: a store with no requests yet and a store whose
/// plan does not include promotions look identical from here, so this never
/// reads as an error.
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) => EmptyMessage(
        icon: Icons.campaign_outlined,
        title: 'No promotions yet',
        body: AppFeatures.digitalPurchases
            ? "Get your store featured in a shared homepage or marketplace placement. If this isn't available on your plan yet, you'll see a note when you submit a request."
            : 'Your promotion requests will appear here.',
      );
}
