import 'package:book_store_app/app/components/custom_refresh_wrapper.dart';
import 'package:book_store_app/app/data/models/loyalty/loyalty_overview_model.dart';
import 'package:book_store_app/app/modules/seller/utils/store_currency.dart';
import 'package:book_store_app/app/modules/seller_loyalty/controllers/seller_loyalty_controller.dart';
import 'package:book_store_app/app/modules/seller_loyalty/widgets/loyalty_shimmer.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoyaltyOverviewTab extends StatelessWidget {
  final SellerLoyaltyController controller;
  const LoyaltyOverviewTab({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoadingOverview.value) return const LoyaltyShimmer();

      final o = controller.overview.value;
      final cells = <Widget>[
        SellerStatCard(label: 'Members', count: o.programMembers, icon: Icons.groups_rounded),
        SellerStatCard(label: 'Points Issued (30d)', valueText: _fmt(o.pointsIssuedLast30Days), icon: Icons.bolt_rounded),
        SellerStatCard(label: 'Points Redeemed', valueText: _fmt(o.pointsRedeemedTotal), icon: Icons.redeem_rounded),
        SellerStatCard(label: 'Revenue (30d)', valueText: StoreCurrency.format(o.revenueFromMembersLast30Days), icon: Icons.payments_outlined),
      ];

      return CustomRefreshWrapper(
        onRefresh: controller.loadOverview,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 48),
          children: [
            if (!o.programEnabled) ...[
              const SellerNoteCard(
                tone: LuxeTone.warn,
                icon: Icons.info_outline_rounded,
                text: "Loyalty program is disabled — buyers can't earn or redeem points. Enable it from the Program tab.",
              ),
              const SizedBox(height: 14),
            ],
            for (var i = 0; i < cells.length; i += 2)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Expanded(child: cells[i]),
                    const SizedBox(width: 10),
                    Expanded(child: cells[i + 1]),
                  ]),
                ),
              ),
            if (o.memberDistribution.isNotEmpty) ...[
              const SizedBox(height: 4),
              SellerFormSection(
                title: 'Tier Distribution',
                child: Column(children: [for (final t in o.memberDistribution) Padding(padding: const EdgeInsets.only(bottom: 12), child: _TierBar(tier: t))]),
              ),
            ],
            if (o.pointsActivityLast30Days.isNotEmpty) ...[
              const SizedBox(height: 14),
              SellerFormSection(
                title: 'Activity Breakdown (30d)',
                child: Column(children: o.pointsActivityLast30Days.entries.map((e) => _ActivityRow(type: e.key, points: e.value)).toList()),
              ),
            ],
          ],
        ),
      );
    });
  }

  String _fmt(int n) => n >= 1000 ? '${(n / 1000).toStringAsFixed(1)}k' : '$n';
}

class _TierBar extends StatelessWidget {
  final LoyaltyTierDistribution tier;
  const _TierBar({required this.tier});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text(tier.tier, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurface))),
            Text('${tier.members} · ${tier.percent}%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
          ],
        ),
        const SizedBox(height: 6),
        LuxeProgressBar(value: tier.percent / 100),
      ],
    );
  }
}

class _ActivityRow extends StatelessWidget {
  final String type;
  final int points;
  const _ActivityRow({required this.type, required this.points});

  String get _label => switch (type) {
        'purchase' => 'Earned from purchases',
        'review' => 'Earned from reviews',
        'referral' => 'Earned from referrals',
        'birthday' => 'Birthday bonuses',
        'redeem' => 'Redeemed for rewards',
        'expire' => 'Expired',
        'adjustment' => 'Manual adjustments',
        _ => type,
      };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final positive = points >= 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(_label, style: TextStyle(fontSize: 13, color: cs.onSurface))),
          Text('${positive ? '+' : ''}$points', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: positive ? const Color(0xFF17A07A) : const Color(0xFFDE4560))),
        ],
      ),
    );
  }
}
