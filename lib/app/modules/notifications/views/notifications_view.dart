import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/components/custom_refresh_wrapper.dart';
import 'package:book_store_app/app/components/shimmer/trip_shimmer.dart';
import 'package:book_store_app/app/modules/notifications/controllers/notifications_controller.dart';
import 'package:book_store_app/app/modules/notifications/widgets/notification_filter_chips.dart';
import 'package:book_store_app/app/modules/notifications/widgets/notification_tile.dart';
import 'package:book_store_app/core/base/base_view.dart';
import 'package:book_store_app/core/widgets/base_empty_view.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NotificationsView extends BaseView<NotificationsController> {
  const NotificationsView({super.key});

  // Theme background (ivory in light mode).
  @override
  Color? get backgroundColor => null;

  @override
  Future<void> Function()? get onRefresh => controller.refresh;

  @override
  PreferredSizeWidget buildAppBar(BuildContext context) {
    return CustomAppBarTwo(title: 'Notifications');
  }

  @override
  Widget buildBody(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 4),
        NotificationFilterChips(controller: controller),
        // Unread count + mark-all-read (same callback as before), below the chips.
        Obx(() {
          final count = controller.unreadCount.value;
          if (count == 0) return const SizedBox(height: 8);
          return Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 4),
            child: Row(children: [
              Expanded(child: Text('$count ${'unread'.tr}', style: TextStyle(fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurfaceVariant))),
              TextButton(
                key: const Key('notificationsMarkAll'),
                style: TextButton.styleFrom(minimumSize: const Size(44, 44), foregroundColor: Luxe.goldDeep),
                onPressed: controller.markAllRead,
                child: Text('Mark all read'.tr, style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
            ]),
          );
        }),
        Expanded(
          child: CustomRefreshWrapper(
            onRefresh: controller.refresh,
            child: Obx(() {
              if (controller.isLoading.value) {
                return const TripShimmer(itemCount: 5);
              }
              final items = controller.filteredNotifications;
              if (items.isEmpty) {
                return BaseEmptyView(
                  icon: Icons.notifications_none_rounded,
                  title: 'No notifications'.tr,
                  subtitle: "You're all caught up — new updates will show up here.".tr,
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.only(bottom: 110),
                itemCount: items.length,
                itemBuilder: (_, i) => LuxeRise(order: i > 4 ? 4 : i, child: NotificationTile(notification: items[i], controller: controller)),
              );
            }),
          ),
        ),
      ],
    );
  }
}
