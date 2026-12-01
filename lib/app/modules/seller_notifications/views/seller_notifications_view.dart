import 'package:book_store_app/config/app_config.dart';
import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/modules/seller/widgets/screen_states.dart';
import 'package:book_store_app/app/modules/seller_notifications/controllers/seller_notifications_controller.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Seller notification preferences: delivery channels (push, email) and
/// topics. There is no WhatsApp or SMS channel.
class SellerNotificationsView extends StatelessWidget {
  SellerNotificationsView({super.key});
  final SellerNotificationsController c = Get.put(SellerNotificationsController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarTwo(title: 'Notifications'),
      body: Obx(() {
        if (c.isLoading.value) return const ListSkeleton(rows: 4, rowHeight: 110);
        if (c.loadFailed.value) {
          return ErrorRetry(message: 'Could not load your notification settings.', onRetry: c.loadPreferences);
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (c.isOsPermissionDenied) ...[
              _PermissionBanner(onTap: c.openSystemSettings),
              const SizedBox(height: 16),
            ],
            SellerFormSection(
              title: 'Delivery',
              child: _Group(children: [
                _Tile(icon: Icons.notifications_none_rounded, title: 'Push notifications', subtitle: 'Alerts on this device', obs: c.pushEnabled, onChanged: () => c.toggle(c.pushEnabled, 'pushEnabled')),
                _Tile(icon: Icons.mail_outline_rounded, title: 'Email notifications', subtitle: 'Alerts sent to your email', obs: c.emailEnabled, onChanged: () => c.toggle(c.emailEnabled, 'emailEnabled')),
              ]),
            ),
            const SizedBox(height: 16),
            SellerFormSection(
              title: 'Topics',
              child: _Group(children: [
                _Tile(icon: Icons.receipt_long_outlined, title: 'Orders & payments', subtitle: 'New orders, shipping, cancellations, payments, low stock', obs: c.orders, onChanged: () => c.toggle(c.orders, 'orders')),
                _Tile(icon: Icons.chat_bubble_outline_rounded, title: 'Customer messages', subtitle: 'New messages from buyers', obs: c.messages, onChanged: () => c.toggle(c.messages, 'messages')),
                _Tile(icon: Icons.campaign_outlined, title: 'Followers & promotions', subtitle: 'New followers and marketing tips', obs: c.promotions, onChanged: () => c.toggle(c.promotions, 'promotions')),
                _Tile(icon: Icons.card_giftcard_outlined, title: 'Loyalty & rewards', subtitle: 'Loyalty program activity', obs: c.loyalty, onChanged: () => c.toggle(c.loyalty, 'loyalty')),
                _Tile(icon: Icons.workspace_premium_outlined, title: AppFeatures.digitalPurchases ? 'Plan & billing' : 'Plan', subtitle: AppFeatures.digitalPurchases ? 'Plan renewal and payment reminders' : 'Updates about your plan', obs: c.subscriptions, onChanged: () => c.toggle(c.subscriptions, 'subscriptions')),
              ]),
            ),
          ]),
        );
      }),
    );
  }
}

class _Group extends StatelessWidget {
  final List<Widget> children;
  const _Group({required this.children});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            children[i],
          ],
        ],
      );
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final RxBool obs;
  final VoidCallback onChanged;
  const _Tile({required this.icon, required this.title, required this.subtitle, required this.obs, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Obx(() => SellerToggleTile(icon: icon, title: title, subtitle: subtitle, value: obs.value, onChanged: onChanged));
  }
}

/// Shown when the OS permission is off: the switches only change a server
/// flag, so this is the one place that says push cannot reach the device.
class _PermissionBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _PermissionBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SellerNoteCard(
      tone: LuxeTone.bad,
      icon: Icons.notifications_off_outlined,
      title: 'Notifications are off for this app',
      text: "Push alerts won't arrive until you allow notifications in your device settings.",
      action: TextButton(
        style: TextButton.styleFrom(minimumSize: const Size(64, 44), padding: EdgeInsets.zero),
        onPressed: onTap,
        child: const Text('Open settings', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }
}
