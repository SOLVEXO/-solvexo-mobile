import 'package:book_store_app/app/components/common_image_view.dart';
import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/data/models/promotions/promotion_request_model.dart';
import 'package:book_store_app/app/modules/seller_activity_log/widgets/activity_log_tile.dart';
import 'package:book_store_app/app/modules/seller_promotions/controllers/promotion_detail_controller.dart';
import 'package:book_store_app/app/modules/seller_promotions/widgets/promotion_card.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Read-only detail screen for a single promotion request: header info from
/// the [PromotionRequestModel] the list already holds, plus its activity
/// timeline rendered with the same [ActivityLogTile] as the activity log.
class PromotionDetailView extends StatelessWidget {
  final PromotionRequestModel request;

  // Per-screen controller, intentionally re-put on each visit.
  late final PromotionDetailController c;

  PromotionDetailView({super.key, required this.request}) {
    c = Get.put(PromotionDetailController(requestId: request.id));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: CustomAppBarTwo(title: kPromotionPlacementLabels[request.placement] ?? request.placement),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 48),
        children: [
          _HeaderCard(request: request),
          const LuxeSectionHeader('Timeline', padding: EdgeInsets.fromLTRB(4, 20, 4, 10)),
          Obx(() {
            if (c.isLoading.value) {
              return const Padding(padding: EdgeInsets.symmetric(vertical: 30), child: Center(child: CircularProgressIndicator(color: Luxe.goldDeep)));
            }
            if (c.logs.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(child: Text('No activity recorded yet.', style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant))),
              );
            }
            return Column(children: c.logs.map((log) => ActivityLogTile(log: log)).toList());
          }),
        ],
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final PromotionRequestModel request;
  const _HeaderCard({required this.request});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final muted = TextStyle(fontSize: 12, color: cs.onSurfaceVariant);
    return LuxeSurface(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: CommonImageView(url: request.creativeUrl, height: 150, width: double.infinity, fit: BoxFit.cover),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: Text(kPromotionPlacementLabels[request.placement] ?? request.placement, style: TextStyle(fontFamily: Luxe.serif, fontSize: 18, fontWeight: FontWeight.w600, color: cs.onSurface))),
              Text('\$${request.priceUSD.toStringAsFixed(2)}', style: TextStyle(fontFamily: Luxe.serif, fontSize: 20, fontWeight: FontWeight.w600, color: cs.onSurface)),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(spacing: 6, runSpacing: 6, children: [
            LuxeBadge(promotionStatusLabel(request.status), tone: promotionStatusTone(request.status)),
            LuxeBadge(request.isPaid ? 'Paid' : 'Payment ${request.paymentStatus}', tone: request.isPaid ? LuxeTone.ok : LuxeTone.warn),
          ]),
          const SizedBox(height: 10),
          Text('${DateFormat('MMM d, yyyy · h:mm a').format(request.startAt.toLocal())} — ${DateFormat('MMM d, yyyy · h:mm a').format(request.endAt.toLocal())}', style: muted),
          if (request.ctaLabel != null && request.ctaLabel!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text('CTA: ${request.ctaLabel}', style: muted),
          ],
          if (request.linkTarget != null && request.linkTarget!.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text('Links to (${request.linkType}): ${request.linkTarget}', style: muted),
          ],
          if (request.message != null && request.message!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text('Note to reviewer: ${request.message}', style: muted),
          ],
          if (request.isRejected && (request.rejectionReason?.isNotEmpty ?? false)) ...[
            const SizedBox(height: 10),
            SellerNoteCard(tone: LuxeTone.bad, icon: Icons.block_rounded, title: 'Rejected', text: request.rejectionReason!),
          ],
        ],
      ),
    );
  }
}
