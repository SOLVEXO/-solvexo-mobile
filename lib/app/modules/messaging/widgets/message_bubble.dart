import 'package:book_store_app/app/components/common_image_view.dart';
import 'package:book_store_app/app/data/models/messaging/message_model.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/utils/app_format.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// A chat bubble (Luxe): mine = ink with white text, theirs = raised surface.
/// Corners and alignment are direction-aware, times stay one LTR unit.
class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMine;

  const MessageBubble({super.key, required this.message, required this.isMine});

  BorderRadiusDirectional get _radius => BorderRadiusDirectional.only(
        topStart: const Radius.circular(20),
        topEnd: const Radius.circular(20),
        bottomStart: Radius.circular(isMine ? 20 : 6),
        bottomEnd: Radius.circular(isMine ? 6 : 20),
      );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Align(
      alignment: isMine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
        child: Column(
          crossAxisAlignment: isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            _buildContent(context),
            const SizedBox(height: 3),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message.createdAt != null ? AppFormat.date('h:mm a', message.createdAt!.toLocal()) : '',
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
                if (isMine) ...[
                  const SizedBox(width: 4),
                  Icon(_statusIcon, size: 13, color: message.status == 'seen' ? Luxe.gold : cs.onSurfaceVariant),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData get _statusIcon => message.status == 'sent' ? Icons.check_rounded : Icons.done_all_rounded;

  Widget _buildContent(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fg = isMine ? Colors.white : cs.onSurface;
    if (message.isDeleted) {
      return _bubbleWrapper(
        context,
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.block_rounded, size: 14, color: fg.withValues(alpha: .7)),
            const SizedBox(width: 6),
            Flexible(child: Text('This message was deleted'.tr, style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: fg.withValues(alpha: .7)))),
          ],
        ),
      );
    }

    switch (message.type) {
      case 'image':
        return _imageBubble(context);
      case 'product_share':
        return _productShareBubble(context);
      default:
        return _bubbleWrapper(context, Text(message.text ?? '', style: TextStyle(fontSize: 14, height: 1.4, color: fg)));
    }
  }

  Widget _bubbleWrapper(BuildContext context, Widget child) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isMine ? Luxe.ink : cs.surface,
        borderRadius: _radius,
        border: isMine ? null : Border.all(color: cs.outlineVariant.withValues(alpha: .7)),
      ),
      child: child,
    );
  }

  Widget _imageBubble(BuildContext context) {
    final url = message.attachments.isNotEmpty ? message.attachments.first.url : null;
    return Semantics(
      button: url != null,
      label: 'Photo message, tap to view full size'.tr,
      child: GestureDetector(
        onTap: url == null ? null : () => _openFullImage(context, url),
        child: ClipRRect(
          borderRadius: _radius,
          child: url != null
              ? CommonImageView(url: url, width: 200, height: 220, fit: BoxFit.cover)
              : _bubbleWrapper(context, Text('Photo'.tr, style: TextStyle(fontSize: 14, color: isMine ? Colors.white : Theme.of(context).colorScheme.onSurface))),
        ),
      ),
    );
  }

  void _openFullImage(BuildContext context, String url) {
    showDialog(
      context: context,
      barrierColor: Luxe.midnight.withValues(alpha: .94),
      builder: (_) => Stack(
        children: [
          Positioned.fill(child: InteractiveViewer(child: CommonImageView(url: url, fit: BoxFit.contain))),
          PositionedDirectional(
            top: MediaQuery.of(context).padding.top + 8,
            end: 16,
            child: Semantics(
              button: true,
              label: 'Close image'.tr,
              child: GestureDetector(
                onTap: () => Get.back(),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: .14), shape: BoxShape.circle),
                  child: const Icon(Icons.close_rounded, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _productShareBubble(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final p = message.productShare;
    if (p == null) return _bubbleWrapper(context, Text('Shared a product'.tr, style: TextStyle(fontSize: 14, color: isMine ? Colors.white : cs.onSurface)));

    return Semantics(
      button: true,
      label: '${'Shared product'.tr}: ${p.title}, ${p.priceText}',
      child: GestureDetector(
        onTap: () => Get.toNamed(Routes.productDetailsView, arguments: p.productId),
        child: Container(
          width: 210,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: cs.outlineVariant.withValues(alpha: .7)),
            boxShadow: Luxe.shadowSoft(false),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 110, width: double.infinity, child: LuxeProductCover(title: p.title, imageUrl: p.image, radius: 14)),
              const SizedBox(height: 8),
              Text(p.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: cs.onSurface)),
              const SizedBox(height: 2),
              Text(p.priceText, style: TextStyle(fontFamily: Luxe.serif, fontSize: 15, fontWeight: FontWeight.w600, color: cs.onSurface)),
            ],
          ),
        ),
      ),
    );
  }
}
