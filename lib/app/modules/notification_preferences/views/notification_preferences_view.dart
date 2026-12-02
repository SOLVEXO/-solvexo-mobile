import 'package:book_store_app/app/components/buyer_states.dart';
import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/modules/notification_preferences/controllers/notification_preferences_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Notification preferences (Luxe). Pattern: the Account settings groups
/// (gold section labels + one raised surface per group) with switches.
/// WhatsApp and SMS are locked "Coming soon": no server flag exists for them.
class NotificationPreferencesView extends StatelessWidget {
  NotificationPreferencesView({super.key});
  final NotificationPreferencesController c = Get.put(NotificationPreferencesController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarTwo(title: 'Notification Preferences'.tr),
      body: Obx(() {
        if (c.isLoading.value) return const BuyerSkeleton(rows: 4, rowHeight: 110);
        if (c.loadFailed.value) return BuyerError(message: 'Could not load your preferences.'.tr, onRetry: c.reload);
        return SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Obx(() => c.isOsPermissionDenied
                  ? Padding(padding: const EdgeInsets.only(bottom: 20), child: _PermissionBanner(onTap: c.openSystemSettings))
                  : const SizedBox.shrink()),
              _Group(header: 'DELIVERY', tiles: [
                _Row(icon: Icons.notifications_none_rounded, title: 'Push Notifications', subtitle: 'Alerts on this device', obs: c.pushEnabled, onChanged: () => c.toggle(c.pushEnabled, 'pushEnabled')),
                _Row(icon: Icons.mail_outline_rounded, title: 'Email Notifications', subtitle: 'Alerts sent to your email', obs: c.emailEnabled, onChanged: () => c.toggle(c.emailEnabled, 'emailEnabled')),
                const _Row(key: Key('lockedWhatsapp'), icon: Icons.chat_outlined, title: 'WhatsApp', subtitle: 'Alerts on WhatsApp', locked: true),
                const _Row(key: Key('lockedSms'), icon: Icons.sms_outlined, title: 'SMS', subtitle: 'Alerts by text message', locked: true),
              ]),
              _Group(header: 'ORDERS', tiles: [
                _Row(icon: Icons.receipt_long_outlined, title: 'Orders & Payments', subtitle: 'Order status updates and payment confirmations', obs: c.orders, onChanged: () => c.toggle(c.orders, 'orders')),
              ]),
              _Group(header: 'MESSAGES', tiles: [
                _Row(icon: Icons.chat_bubble_outline_rounded, title: 'Seller Messages', subtitle: 'New messages from sellers', obs: c.messages, onChanged: () => c.toggle(c.messages, 'messages')),
              ]),
              _Group(header: 'REWARDS & OFFERS', tiles: [
                _Row(icon: Icons.stars_outlined, title: 'Loyalty & Rewards', subtitle: 'Points earned and tier upgrades', obs: c.loyalty, onChanged: () => c.toggle(c.loyalty, 'loyalty')),
                _Row(icon: Icons.local_offer_outlined, title: 'Promotions & Offers', subtitle: 'Deals and marketing updates', obs: c.promotions, onChanged: () => c.toggle(c.promotions, 'promotions')),
              ]),
              _Group(header: 'MEMBERSHIPS', tiles: [
                _Row(icon: Icons.card_membership_outlined, title: 'Store Memberships', subtitle: 'Renewal reminders and billing updates', obs: c.subscriptions, onChanged: () => c.toggle(c.subscriptions, 'subscriptions')),
              ]),
            ],
          ),
        );
      }),
    );
  }
}

// Warns when the OS permission is actually off: the switches only control a
// backend flag and have no bearing on whether push can reach this device.
class _PermissionBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _PermissionBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: cs.error.withValues(alpha: .08), borderRadius: BorderRadius.circular(20), border: Border.all(color: cs.error.withValues(alpha: .3))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.notifications_off_outlined, color: cs.error, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Notifications are off for this app'.tr, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: cs.onSurface)),
                const SizedBox(height: 2),
                Text('Push alerts won’t arrive until you allow notifications in your device settings.'.tr, style: TextStyle(fontSize: 12, height: 1.4, color: cs.onSurfaceVariant)),
                GestureDetector(
                  onTap: onTap,
                  behavior: HitTestBehavior.opaque,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Align(alignment: AlignmentDirectional.centerStart, child: Text('Open Settings'.tr, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Luxe.goldDeep))),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  final String header;
  final List<Widget> tiles;
  const _Group({required this.header, required this.tiles});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
            child: Text(header.tr.toUpperCase(), style: const TextStyle(fontSize: 12, letterSpacing: 1.5, fontWeight: FontWeight.w600, color: Luxe.goldDeep)),
          ),
          LuxeSurface(
            child: Column(
              children: [
                for (var i = 0; i < tiles.length; i++) ...[
                  tiles[i],
                  if (i < tiles.length - 1) Divider(height: 1, indent: 62, color: cs.outlineVariant),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final RxBool? obs;
  final VoidCallback? onChanged;
  final bool locked;
  const _Row({super.key, required this.icon, required this.title, required this.subtitle, this.obs, this.onChanged, this.locked = false});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Opacity(
      opacity: locked ? .6 : 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 10, 10),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: Luxe.gold.withValues(alpha: .16), borderRadius: BorderRadius.circular(13)),
                child: Icon(icon, size: 20, color: Luxe.goldDeep),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title.tr, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: cs.onSurface)),
                    const SizedBox(height: 2),
                    Text(subtitle.tr, style: TextStyle(fontSize: 12, height: 1.3, color: cs.onSurfaceVariant)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (locked)
                LuxeBadge('Coming soon'.tr, tone: LuxeTone.blue)
              else
                Obx(() => Switch(value: obs!.value, onChanged: (_) => onChanged!(), activeColor: Luxe.onGold, activeTrackColor: Luxe.gold)),
            ],
          ),
        ),
      ),
    );
  }
}
