import 'package:book_store_app/app/components/common_image_view.dart';
import 'package:book_store_app/app/data/models/messaging/conversation_model.dart';
import 'package:book_store_app/app/modules/seller/widgets/seller_sheet.dart';
import 'package:book_store_app/app/modules/seller_messages/controllers/seller_messages_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Seller inbox row (Luxe, same pattern as the buyer one) plus the seller-only
/// inbox management: pin / mute indicators and a long-press actions sheet.
class ConversationTile extends StatelessWidget {
  final ConversationModel conversation;
  final SellerMessagesController controller;
  final VoidCallback onTap;

  const ConversationTile({super.key, required this.conversation, required this.controller, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final unread = conversation.unreadFor('seller');
    final name = conversation.peerName('seller');
    final avatar = conversation.peerAvatar('seller');
    final initial = name.trim().isNotEmpty ? name.trim().characters.first.toUpperCase() : '?';
    return Semantics(
      button: true,
      label: name,
      child: GestureDetector(
        onTap: onTap,
        onLongPress: () => _showActionsSheet(context),
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: unread > 0 ? Luxe.gold : cs.outlineVariant.withValues(alpha: .7), width: unread > 0 ? 1.4 : 1),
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
                    Row(children: [
                      if (conversation.isPinned) Padding(padding: const EdgeInsetsDirectional.only(end: 4), child: Icon(Icons.push_pin_rounded, size: 14, color: cs.onSurfaceVariant)),
                      Expanded(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, fontWeight: unread > 0 ? FontWeight.w700 : FontWeight.w500, color: cs.onSurface))),
                      if (conversation.isPriority) const Padding(padding: EdgeInsetsDirectional.only(start: 6), child: LuxeBadge('Priority', tone: LuxeTone.warn, icon: Icons.workspace_premium_rounded)),
                    ]),
                    const SizedBox(height: 2),
                    Row(children: [
                      if (conversation.isMuted) Padding(padding: const EdgeInsetsDirectional.only(end: 4), child: Icon(Icons.volume_off_rounded, size: 14, color: cs.onSurfaceVariant)),
                      Expanded(
                        child: Text(
                          conversation.lastMessage?.previewText ?? 'No messages yet',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, fontWeight: unread > 0 ? FontWeight.w600 : FontWeight.w400, color: unread > 0 ? cs.onSurface : cs.onSurfaceVariant),
                        ),
                      ),
                    ]),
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
    if (diff.inMinutes < 1) return 'now';
    if (diff.inHours < 1) return '${diff.inMinutes}m';
    if (diff.inHours < 24 && now.day == local.day) return DateFormat('h:mm a').format(local);
    if (diff.inDays < 7) return DateFormat('EEE').format(local);
    return DateFormat('MMM d').format(local);
  }

  void _showActionsSheet(BuildContext context) {
    showSellerSheet<void>(
      SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 10, 0, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 8), decoration: BoxDecoration(color: Theme.of(context).colorScheme.outlineVariant, borderRadius: BorderRadius.circular(2))),
              _ActionRow(
                icon: conversation.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                label: conversation.isPinned ? 'Unpin' : 'Pin to top',
                onTap: () {
                  Get.back();
                  controller.togglePin(conversation);
                },
              ),
              _ActionRow(
                icon: conversation.isMuted ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                label: conversation.isMuted ? 'Unmute' : 'Mute',
                onTap: () {
                  Get.back();
                  controller.toggleMute(conversation);
                },
              ),
              _ActionRow(
                icon: conversation.isArchived ? Icons.unarchive_rounded : Icons.archive_outlined,
                label: conversation.isArchived ? 'Restore to inbox' : 'Archive',
                onTap: () {
                  Get.back();
                  controller.toggleArchive(conversation);
                },
              ),
              _ActionRow(
                icon: Icons.delete_outline_rounded,
                label: 'Delete conversation',
                danger: true,
                onTap: () {
                  Get.back();
                  controller.deleteConversation(conversation);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  const _ActionRow({required this.icon, required this.label, required this.onTap, this.danger = false});

  @override
  Widget build(BuildContext context) => SellerSectionRow(icon: icon, title: label, danger: danger, onTap: onTap);
}
