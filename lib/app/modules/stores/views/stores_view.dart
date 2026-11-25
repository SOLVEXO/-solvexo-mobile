import 'package:book_store_app/app/components/buyer_states.dart';
import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/components/custom_refresh_wrapper.dart';
import 'package:book_store_app/app/modules/stores/controllers/stores_controller.dart';
import 'package:book_store_app/app/modules/stores/widgets/store_card.dart';
import 'package:book_store_app/app/modules/stores/widgets/store_sort_chips.dart';
import 'package:book_store_app/app/modules/stores/widgets/stores_shimmer.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Stores browse (Luxe): sort chips + a list of raised store cards.
class StoresView extends StatelessWidget {
  StoresView({super.key});

  final StoresController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarTwo(title: 'Stores'.tr),
      body: Column(
        children: [
          const SizedBox(height: 4),
          StoreSortChips(),
          const SizedBox(height: 8),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) return const StoresShimmer();
              if (controller.stores.isEmpty) {
                return BuyerEmpty(icon: Icons.storefront_outlined, title: 'No stores found'.tr, body: 'Check back soon'.tr);
              }
              return CustomRefreshWrapper(
                onRefresh: controller.refreshStores,
                child: NotificationListener<ScrollNotification>(
                  onNotification: (n) {
                    if (n.metrics.pixels >= n.metrics.maxScrollExtent - 200) controller.loadMore();
                    return false;
                  },
                  child: ListView.separated(
                    padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 28),
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: controller.stores.length + (controller.hasMore.value ? 1 : 0),
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      if (i >= controller.stores.length) {
                        return Obx(() => controller.isFetchingMore.value
                            ? const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator(strokeWidth: 2)))
                            : const SizedBox.shrink());
                      }
                      return LuxeRise(order: i > 5 ? 5 : i, child: StoreCard(store: controller.stores[i]));
                    },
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
