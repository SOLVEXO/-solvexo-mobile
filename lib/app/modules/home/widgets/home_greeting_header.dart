import 'package:book_store_app/app/modules/home/widgets/currency_selector.dart';
import 'package:book_store_app/app/modules/home/widgets/icon_badge.dart';
import 'package:book_store_app/app/modules/messaging/controllers/messaging_badge_controller.dart';
import 'package:book_store_app/app/modules/notifications/controllers/notifications_badge_controller.dart';
import 'package:book_store_app/app/modules/profile/controllers/profile_controller.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/config/resources/app_icons.dart';
import 'package:book_store_app/core/design/edudeen_logo.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Home's flat greeting header — replaces the gradient `MainAppBar` on this
/// screen only (that component still backs other buyer screens, so it's
/// left untouched). Cart has its own bottom-nav tab already, so it isn't
/// duplicated here; messaging has no other entry point, so its icon stays.
class HomeGreetingHeader extends StatelessWidget {
  const HomeGreetingHeader({super.key});

  String get _timeGreeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final profileController = Get.isRegistered<ProfileController>()
        ? Get.find<ProfileController>()
        : Get.put(ProfileController(), permanent: true);
    final messagingBadge = Get.put(MessagingBadgeController());
    final notificationsBadge = Get.put(NotificationsBadgeController());

    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 6, 20, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Obx(() {
              final user = profileController.user.value;
              final named = user?.name.trim().isNotEmpty ?? false;
              final name = named ? user!.name.trim() : 'Welcome'.tr;
              final address = user?.address?.trim();

              return Row(
                children: [
                  // Avatar: the buyer's initial, or the logo for a guest.
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Luxe.ivory,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: Luxe.shadowGold,
                    ),
                    alignment: Alignment.center,
                    child: named
                        ? Text(
                            name.characters.first.toUpperCase(),
                            style: const TextStyle(
                              fontFamily: Luxe.serif,
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: Luxe.onGold,
                            ),
                          )
                        : const EdudeenLogo(size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _timeGreeting.tr,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: Luxe.serif,
                            fontSize: 20,
                            height: 1.15,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface,
                          ),
                        ),
                        if (address != null && address.isNotEmpty)
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 13,
                                color: cs.onSurfaceVariant,
                              ),
                              const SizedBox(width: 2),
                              Expanded(
                                child: Text(
                                  address,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              );
            }),
          ),
          const SizedBox(width: 6),
          const CurrencySelector(compact: true),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => Get.toNamed(Routes.messagesView),
            child: Obx(
              () => IconBadge(
                icon: AppIcons.messageIcon,
                count: messagingBadge.unreadCount.value,
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => Get.toNamed(Routes.notifications),
            child: Obx(
              () => IconBadge(
                icon: AppIcons.notificationIcon,
                count: notificationsBadge.unreadCount.value,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
