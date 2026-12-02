import 'package:book_store_app/app/components/common_image_view.dart';
import 'package:book_store_app/app/components/custom_confirm_dialog.dart';
import 'package:book_store_app/app/components/buyer_states.dart';
import 'package:book_store_app/app/modules/messaging/controllers/chat_controller.dart';
import 'package:book_store_app/app/modules/messaging/widgets/chat_input_bar.dart';
import 'package:book_store_app/app/modules/messaging/widgets/chat_shimmer.dart';
import 'package:book_store_app/app/modules/messaging/widgets/message_bubble.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Buyer ↔ seller chat (Luxe). Pattern: the support-chat screen (gold avatar
/// header, ink/gold bubbles, pill input with a gold send button).
class ChatView extends StatelessWidget {
  ChatView({super.key});

  final ChatController c = Get.put(ChatController());

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: _ChatAppBar(c: c),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              if (c.isLoading.value) return const ChatShimmer();

              if (c.messages.isEmpty) {
                return BuyerEmpty(icon: Icons.waving_hand_outlined, title: 'Say hello'.tr, body: 'Start the conversation'.tr);
              }

              // Newest-first for `reverse: true` — index 0 renders at the
              // bottom (visually "now"), matching normal chat apps.
              final displayList = c.messages.reversed.toList();

              return ListView.builder(
                controller: c.scrollController,
                reverse: true,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                itemCount: displayList.length + (c.hasOlder.value ? 1 : 0),
                itemBuilder: (_, i) {
                  if (c.hasOlder.value && i == displayList.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Center(
                        child: c.isLoadingOlder.value
                            ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: cs.primary))
                            : const SizedBox.shrink(),
                      ),
                    );
                  }
                  final message = displayList[i];
                  return MessageBubble(message: message, isMine: message.isMine(c.myUserId));
                },
              );
            }),
          ),
          ChatInputBar(c: c),
        ],
      ),
    );
  }
}

class _ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  final ChatController c;
  const _ChatAppBar({required this.c});

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AppBar(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: 72,
      leadingWidth: 64,
      leading: Padding(
        padding: const EdgeInsetsDirectional.only(start: 12),
        child: Semantics(
          button: true,
          label: 'Back'.tr,
          child: GestureDetector(
            onTap: () => Get.back(),
            behavior: HitTestBehavior.opaque,
            child: Center(
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(15), border: Border.all(color: cs.outlineVariant)),
                child: Icon(Icons.arrow_back_rounded, size: 22, color: cs.onSurface),
              ),
            ),
          ),
        ),
      ),
      titleSpacing: 4,
      title: Obx(() {
        final avatar = c.peerAvatar.value;
        final name = c.conversation.value?.peerName(c.myRole) ?? c.initialPeerName;
        final initial = name.trim().isNotEmpty ? name.trim().characters.first.toUpperCase() : '?';
        return Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(gradient: Luxe.goldGradient, borderRadius: BorderRadius.circular(14)),
              clipBehavior: Clip.antiAlias,
              alignment: Alignment.center,
              child: avatar != null && avatar.isNotEmpty
                  ? CommonImageView(url: avatar, width: 42, height: 42, fit: BoxFit.cover)
                  : Text(initial, style: const TextStyle(fontFamily: Luxe.serif, fontSize: 18, fontWeight: FontWeight.w600, color: Luxe.onGold)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: Luxe.serif, fontSize: 17, fontWeight: FontWeight.w600, color: cs.onSurface)),
                  if (c.peerIsTyping.value)
                    Text('typing…'.tr, style: const TextStyle(fontSize: 12, color: Luxe.goldDeep))
                  else if (c.peerIsOnline.value)
                    Text('Online'.tr, style: const TextStyle(fontSize: 12, color: Color(0xFF2E9B6B))),
                ],
              ),
            ),
          ],
        );
      }),
      actions: [
        PopupMenuButton<String>(
          tooltip: 'More'.tr,
          icon: Icon(Icons.more_vert_rounded, color: cs.onSurface),
          color: cs.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          onSelected: (value) {
            if (value == 'block') _confirmBlock(context);
            if (value == 'report') _showReportSheet(context);
          },
          itemBuilder: (_) => [
            PopupMenuItem(
              value: 'block',
              height: 48,
              child: Row(children: [
                const Icon(Icons.block_rounded, size: 18, color: Color(0xFFDE4560)),
                const SizedBox(width: 10),
                Text('Block'.tr, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFFDE4560))),
              ]),
            ),
            PopupMenuItem(
              value: 'report',
              height: 48,
              child: Row(children: [
                Icon(Icons.flag_outlined, size: 18, color: cs.onSurfaceVariant),
                const SizedBox(width: 10),
                Text('Report'.tr, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: cs.onSurface)),
              ]),
            ),
          ],
        ),
      ],
    );
  }

  void _confirmBlock(BuildContext context) {
    CustomConfirmDialog.show(
      context,
      title: 'Block this conversation?',
      message: "You will no longer receive messages from them, and they won't be notified.",
      confirmLabel: 'Block',
      confirmColor: const Color(0xFFDE4560),
      onConfirm: c.blockPeer,
    );
  }

  void _showReportSheet(BuildContext context) {
    const reasons = {
      'spam': 'Spam',
      'harassment': 'Harassment',
      'inappropriate_content': 'Inappropriate content',
      'fraud': 'Fraud or scam',
      'other': 'Other',
    };
    final cs = Theme.of(context).colorScheme;
    showModalBottomSheet(
      context: context,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: cs.outlineVariant, borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 16),
                Text('Report this conversation'.tr, style: TextStyle(fontFamily: Luxe.serif, fontSize: 17, fontWeight: FontWeight.w600, color: cs.onSurface)),
                const SizedBox(height: 14),
                ...reasons.entries.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: LuxeOptionCard(
                      selected: false,
                      onTap: () {
                        Navigator.pop(ctx);
                        c.reportConversation(e.key);
                      },
                      child: Text(e.value.tr, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: cs.onSurface)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
