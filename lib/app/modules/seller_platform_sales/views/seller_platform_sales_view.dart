import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/data/models/marketing/campaign_model.dart';
import 'package:book_store_app/app/modules/seller/widgets/screen_states.dart';
import 'package:book_store_app/app/modules/seller/widgets/seller_sheet.dart';
import 'package:book_store_app/app/modules/seller_platform_sales/controllers/seller_platform_sales_controller.dart';
import 'package:book_store_app/app/modules/seller_products/widgets/product_list_actions.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Platform Sales (English, seller panel). Opened from Settings and from
/// the `platform_campaign_live` notification.
class SellerPlatformSalesView extends GetView<SellerPlatformSalesController> {
  const SellerPlatformSalesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBarTwo(title: 'Platform sales'),
      body: Obx(() {
        if (controller.isLoading.value) return const ListSkeleton(rows: 3, rowHeight: 140);
        if (controller.failed.value) {
          return ErrorRetry(message: 'Could not load the platform sales.', onRetry: controller.load);
        }
        if (controller.campaigns.isEmpty) {
          return RefreshIndicator(
            color: Luxe.goldDeep,
            onRefresh: controller.load,
            child: ListView(physics: const AlwaysScrollableScrollPhysics(), children: const [
              SizedBox(height: 120),
              EmptyMessage(
                icon: Icons.local_offer_outlined,
                title: 'No platform sales right now',
                body: 'When Edudeen runs a sale you can choose which products take part. '
                    'We will send you a notification when one starts.',
              ),
            ]),
          );
        }
        return RefreshIndicator(
          color: Luxe.goldDeep,
          onRefresh: controller.load,
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            itemCount: controller.campaigns.length + 1,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) => i == 0
                ? const SellerNoteCard(
                    icon: Icons.info_outline_rounded,
                    text: 'Each product can be in a platform sale or in Premium, not both. Sale prices are set by Edudeen.',
                  )
                : _CampaignCard(campaign: controller.campaigns[i - 1], controller: controller),
          ),
        );
      }),
    );
  }
}

class _CampaignCard extends StatelessWidget {
  const _CampaignCard({required this.campaign, required this.controller});
  final CampaignModel campaign;
  final SellerPlatformSalesController controller;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final upcoming = campaign.startDate != null && campaign.startDate!.isAfter(DateTime.now());
    final df = DateFormat('d MMM y');
    final dates = [
      if (campaign.startDate != null) df.format(campaign.startDate!.toLocal()),
      if (campaign.endDate != null) df.format(campaign.endDate!.toLocal()),
    ].join(' – ');
    return LuxeSurface(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Text(campaign.name, style: TextStyle(fontFamily: Luxe.serif, fontSize: 18, fontWeight: FontWeight.w600, color: cs.onSurface))),
          const SizedBox(width: 8),
          LuxeBadge(upcoming ? 'Coming soon' : 'Live', tone: upcoming ? LuxeTone.muted : LuxeTone.ok),
        ]),
        if (campaign.hasDiscount) Padding(padding: const EdgeInsets.only(top: 4), child: Text(campaign.discountLabel, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Luxe.goldDeep))),
        if (dates.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2), child: Text(dates, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant))),
        if ((campaign.description ?? '').isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(campaign.description!, style: TextStyle(fontSize: 14, height: 1.4, color: cs.onSurface)),
        ],
        if (campaign.isPlatformSponsored) ...[
          const SizedBox(height: 8),
          const LuxeBadge('Funded by Edudeen', tone: LuxeTone.gold, icon: Icons.volunteer_activism_outlined),
        ],
        const SizedBox(height: 14),
        LuxeButton(key: Key('chooseProducts_${campaign.id}'), label: 'Choose products', height: 48, onPressed: () => _openPicker(context)),
      ]),
    );
  }

  Future<void> _openPicker(BuildContext context) async {
    controller.loadProducts();
    await showSellerSheet<void>(_ProductPicker(campaign: campaign, controller: controller));
  }
}

class _ProductPicker extends StatefulWidget {
  const _ProductPicker({required this.campaign, required this.controller});
  final CampaignModel campaign;
  final SellerPlatformSalesController controller;

  @override
  State<_ProductPicker> createState() => _ProductPickerState();
}

class _ProductPickerState extends State<_ProductPicker> {
  Set<String>? _chosen;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.8,
        child: Obx(() {
          if (c.productsLoading.value) return const ListSkeleton(rows: 6, rowHeight: 56);
          if (c.productsFailed.value) return ErrorRetry(message: 'Could not load your products.', onRetry: c.loadProducts);
          if (c.products.isEmpty) {
            return const EmptyMessage(icon: Icons.inventory_2_outlined, title: 'No live products', body: 'Only live products can join a sale.');
          }
          final chosen = _chosen ??= c.productIdsIn(widget.campaign);
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Text('Products in "${widget.campaign.name}"', style: TextStyle(fontFamily: Luxe.serif, fontSize: 18, fontWeight: FontWeight.w600, color: cs.onSurface)),
            ),
            if (c.moreProducts.value)
              Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Text('Showing your first 100 live products.', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant))),
            Expanded(
              child: ListView(padding: const EdgeInsets.symmetric(horizontal: 12), children: [
                for (final p in c.products)
                  CheckboxListTile(
                    key: Key('pick_${p.id}'),
                    value: chosen.contains(p.id),
                    activeColor: Luxe.brand,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                    title: Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: p.inPremium ? Text('In Premium (${p.premiumPercent}% off for members)') : null,
                    onChanged: (v) => setState(() => v == true ? chosen.add(p.id) : chosen.remove(p.id)),
                  ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: LuxeButton(
                key: const Key('saveSaleProducts'),
                label: 'Save',
                height: 52,
                loading: c.saving.value,
                onPressed: c.saving.value
                    ? null
                    : () async {
                        final skipped = await c.save(widget.campaign, chosen);
                        if (!mounted) return;
                        _chosen = null;
                        Get.back();
                        if (skipped.isNotEmpty) await showSkipped(skipped);
                      },
              ),
            ),
          ]);
        }),
      ),
    );
  }
}
