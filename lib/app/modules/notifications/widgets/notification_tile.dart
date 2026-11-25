import 'package:book_store_app/app/data/models/common_models/notification_model.dart';
import 'package:book_store_app/app/modules/notifications/controllers/notifications_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// One notification card: type icon, title, body, time and an unread dot.
class NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final NotificationsController controller;

  const NotificationTile({super.key, required this.notification, required this.controller});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final unread = !notification.isRead;
    return Semantics(
      button: true,
      label: notification.title,
      child: GestureDetector(
        onTap: () => controller.openNotification(notification),
        behavior: HitTestBehavior.opaque,
        child: Container(
          margin: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: unread ? Luxe.gold.withValues(alpha: .6) : cs.outlineVariant.withValues(alpha: .7), width: unread ? 1.4 : 1),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(color: _tone(notification.type).$1.withValues(alpha: .16), borderRadius: BorderRadius.circular(15)),
                child: Icon(_icon(notification.type), color: _tone(notification.type).$1, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                        child: Text(notification.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14.5, height: 1.25, fontWeight: unread ? FontWeight.w800 : FontWeight.w600, color: cs.onSurface)),
                      ),
                      const SizedBox(width: 8),
                      Text(_timeAgo(notification.createdAt), style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant)),
                    ]),
                    const SizedBox(height: 4),
                    Text(notification.body, maxLines: 3, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, height: 1.4, color: cs.onSurfaceVariant)),
                    const SizedBox(height: 8),
                    LuxeBadge(_label(notification.type).tr, tone: _tone(notification.type).$2),
                  ],
                ),
              ),
              if (unread)
                Container(width: 9, height: 9, margin: const EdgeInsetsDirectional.only(start: 8, top: 4), decoration: const BoxDecoration(color: Luxe.gold, shape: BoxShape.circle)),
            ],
          ),
        ),
      ),
    );
  }

  (Color, LuxeTone) _tone(NotificationType t) => switch (t) {
        NotificationType.order => (Luxe.goldDeep, LuxeTone.gold),
        NotificationType.message => (Luxe.royal, LuxeTone.blue),
        NotificationType.promo => (const Color(0xFFB97A14), LuxeTone.warn),
        NotificationType.system => (const Color(0xFF7C5CC4), LuxeTone.muted),
      };

  IconData _icon(NotificationType t) => switch (t) {
        NotificationType.order => Icons.receipt_long_rounded,
        NotificationType.message => Icons.chat_bubble_rounded,
        NotificationType.promo => Icons.local_offer_rounded,
        NotificationType.system => Icons.notifications_rounded,
      };

  String _label(NotificationType t) => switch (t) {
        NotificationType.order => 'ORDER',
        NotificationType.message => 'MESSAGE',
        NotificationType.promo => 'PROMO',
        NotificationType.system => 'SYSTEM',
      };

  static String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'now'.tr;
    if (diff.inMinutes < 60) return '${diff.inMinutes}${'m ago'.tr}';
    if (diff.inHours < 24) return '${diff.inHours}${'h ago'.tr}';
    return '${diff.inDays}${'d ago'.tr}';
  }
}
