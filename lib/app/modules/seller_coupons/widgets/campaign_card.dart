import 'package:book_store_app/app/components/common_image_view.dart';
import 'package:book_store_app/app/data/models/marketing/campaign_model.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CampaignCard extends StatelessWidget {
  final CampaignModel campaign;
  final bool isProcessing;
  final VoidCallback onJoin;
  final VoidCallback onLeave;

  const CampaignCard({super.key, required this.campaign, required this.isProcessing, required this.onJoin, required this.onLeave});

  String get _endLabel {
    final end = campaign.endDate;
    if (end == null) return '';
    if (campaign.isEnded) return 'Campaign ended';
    final days = end.difference(DateTime.now()).inDays;
    if (days <= 0) return 'Ends today';
    if (days == 1) return 'Ends tomorrow';
    if (days <= 30) return 'Ends in $days days';
    return 'Ends ${DateFormat('MMM d, yyyy').format(end)}';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: campaign.isJoined ? Luxe.gold : cs.outlineVariant.withValues(alpha: .7), width: campaign.isJoined ? 1.4 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (campaign.bannerImage != null && campaign.bannerImage!.isNotEmpty)
            Stack(
              children: [
                CommonImageView(url: campaign.bannerImage, height: 110, width: double.infinity, fit: BoxFit.cover),
                if (campaign.isJoined) const PositionedDirectional(top: 8, end: 8, child: LuxeBadge('Joined', tone: LuxeTone.ok, icon: Icons.check_rounded)),
              ],
            ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(child: Text(campaign.name, style: TextStyle(fontFamily: Luxe.serif, fontSize: 17, fontWeight: FontWeight.w600, color: cs.onSurface))),
                  if (campaign.isJoined && (campaign.bannerImage == null || campaign.bannerImage!.isEmpty)) const LuxeBadge('Joined', tone: LuxeTone.ok, icon: Icons.check_rounded),
                ]),
                if (campaign.description != null && campaign.description!.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(campaign.description!, maxLines: 3, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, height: 1.4, color: cs.onSurfaceVariant)),
                ],
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  if (campaign.hasDiscount) LuxeBadge(campaign.discountLabel, tone: LuxeTone.gold),
                  if (_endLabel.isNotEmpty) LuxeBadge(_endLabel, tone: campaign.isEnded ? LuxeTone.bad : LuxeTone.muted, icon: Icons.event_outlined),
                ]),
                const SizedBox(height: 12),
                // Platform-sponsored campaigns auto-apply to every store:
                // join/leave are rejected server-side, so nothing to do here.
                if (campaign.isPlatformSponsored)
                  const LuxeBadge('Platform sale · auto-included', tone: LuxeTone.blue, icon: Icons.storefront_rounded)
                else if (campaign.isJoined)
                  LuxeButton(label: 'Leave', style: LuxeButtonStyle.danger, height: 48, loading: isProcessing, onPressed: isProcessing ? null : onLeave)
                else
                  LuxeButton(label: 'Join', height: 48, loading: isProcessing, onPressed: isProcessing ? null : onJoin),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
