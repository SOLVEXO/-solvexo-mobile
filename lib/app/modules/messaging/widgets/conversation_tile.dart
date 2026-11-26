import 'package:book_store_app/app/components/common_image_view.dart';
import 'package:book_store_app/app/data/models/messaging/conversation_model.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/utils/app_format.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// One inbox row (Luxe): gold-initial avatar, store name, last-message
/// preview, a calm timestamp and a gold unread dot with the count.
class ConversationTile extends StatelessWidget {
  final ConversationModel conversation;
  final VoidCallback onTap;

  const ConversationTile({super.key, required this.conversation, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final unread = conversation.unreadFor('user');
    final name = conversation.peerName('user');
    final avatar = conversation.peerAvatar('user');
    final initial = name.trim().isNotEmpty ? name.trim().characters.first.toUpperCase() : '?';
    final preview = conversation.lastMessage?.previewText ?? 'Start the conversation'.tr;

    return Semantics(
      button: true,
      label: name,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: unread > 0 ? Luxe.gold : cs.outlineVariant.withValues(alpha: .7), width: unread > 0 ? 1.4 : 1),
            boxShadow: Luxe.shadowSoft(false),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(gradient: Luxe.goldGradient, borderRadius: BorderRadius.circular(16)),
                clipBehavior: Clip.antiAlias,
                alignment: Alignment.center,
                child: avatar != null && avatar.isNotEmpty
                    ? CommonImageView(url: avatar, width: 48, height: 48, fit: BoxFit.cover)
                    : Text(initial, style: const TextStyle(fontFamily: Luxe.serif, fontSize: 20, fontWeight: FontWeight.w600, color: Luxe.onGold)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: cs.onSurface)),
                    const SizedBox(height: 2),
                    Text(
                      preview,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, fontWeight: unread > 0 ? FontWeight.w600 : FontWeight.w400, color: unread > 0 ? cs.onSurface : cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(_relativeTime(conversation.updatedAt), style: TextStyle(fontSize: 12, color: unread > 0 ? Luxe.goldDeep : cs.onSurfaceVariant)),
                  if (unread > 0) ...[
                    const SizedBox(height: 6),
                    Container(
                      constraints: const BoxConstraints(minWidth: 22),
                      height: 22,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: Luxe.gold, borderRadius: BorderRadius.circular(11)),
                      child: Text(unread > 99 ? '99+' : '$unread', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Luxe.onGold)),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _relativeTime(DateTime? dt) {
    if (dt == null) return '';
    final local = dt.toLocal();
    final now = DateTime.now();
    final diff = now.difference(local);
    if (diff.inMinutes < 1) return 'now'.tr;
    if (diff.inHours < 1) return AppFormat.ltr('${diff.inMinutes} ${'min'.tr}');
    if (diff.inHours < 24 && now.day == local.day) return AppFormat.date('h:mm a', local);
    if (diff.inDays < 7) return AppFormat.date('EEE', local);
    return AppFormat.date('MMM d', local);
  }
}
