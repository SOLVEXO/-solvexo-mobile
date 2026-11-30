import 'package:book_store_app/utils/custom_alert_dialog_util.dart';
import 'package:book_store_app/app/modules/auth/controller/auth_controller.dart';
import 'package:book_store_app/app/modules/seller/widgets/screen_states.dart';
import 'package:book_store_app/app/modules/seller_stores/controllers/seller_stores_controller.dart';
import 'package:book_store_app/app/modules/seller_stores/widgets/store_card.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Store picker. One store per seller (backend: a second create-store -> 409),
/// so a single store opens the Dashboard directly and 0 stores go to the
/// onboarding wizard; this list only appears for legacy sellers with more
/// than one store. There is no "Create New Store".
class SellerStoresView extends StatelessWidget {
  SellerStoresView({super.key});

  final SellerStoresController controller = Get.put(SellerStoresController());

  void _confirmLogout() {
    showCustomDialog(
      title: 'Logout',
      content: 'Are you sure you want to logout?',
      leftButtonName: 'Cancel',
      rightButtonName: 'Logout',
      onLeftButtonTap: () => Get.back(),
      onRightButtonTap: () async {
        await Get.put(AuthController()).logout();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) return const ListSkeleton(rows: 3, rowHeight: 120);
          if (controller.loadFailed.value) {
            return ErrorRetry(message: 'Could not load your store.', onRetry: controller.refreshStores);
          }
          return RefreshIndicator(
            onRefresh: controller.refreshStores,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(controller.userName.value.isEmpty ? 'Welcome' : controller.userName.value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
                      const SizedBox(height: 2),
                      Text('Choose a store', style: TextStyle(fontFamily: Luxe.serif, fontSize: 28, fontWeight: FontWeight.w600, color: cs.onSurface)),
                    ]),
                  ),
                  IconButton(
                    key: const Key('stores_logout'),
                    tooltip: 'Log out',
                    constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                    onPressed: _confirmLogout,
                    icon: Icon(Icons.logout_rounded, color: cs.onSurface),
                  ),
                ]),
                const SizedBox(height: 4),
                Text('${controller.stores.length} stores on this account',
                    style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
                const SizedBox(height: 16),
                if (controller.stores.isEmpty)
                  const EmptyMessage(icon: Icons.storefront_outlined, title: 'No stores yet', body: 'Pull down to refresh.')
                else
                  for (final s in controller.stores) ...[
                    StoreCard(store: s, onOpen: () => controller.openStore(s)),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          );
        }),
      ),
    );
  }
}
