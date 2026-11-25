import 'dart:async';

import 'package:book_store_app/app/data/models/marketing/public_campaign_model.dart';
import 'package:book_store_app/app/modules/home/controllers/home_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

/// "Deals & Campaigns" — one currently-active platform marketing campaign
/// shown full-width at a time, auto-advancing every 5s (same cadence/pattern
/// as the hero `BannerCarousel`), each with a live countdown to its
/// `endDate` — the flash-deal treatment used by most large marketplace apps.
/// Renders nothing while unloaded/empty (never a broken section).
class CampaignsSection extends StatefulWidget {
  const CampaignsSection({super.key});

  @override
  State<CampaignsSection> createState() => _CampaignsSectionState();
}

class _CampaignsSectionState extends State<CampaignsSection> {
  final HomeController controller = Get.find<HomeController>();
  final PageController _pageController = PageController();
  final RxInt _pageIndex = 0.obs;
  Timer? _autoScrollTimer;

  @override
  void initState() {
    super.initState();
    // Started once here (not from `build()`) and cancelled in `dispose()` —
    // same fix/reasoning as `BannerCarousel`'s auto-scroll timer: a timer
    // kicked off from `build()` restarts on every rebuild and stacks up.
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!mounted) return;
      final campaigns = controller.campaigns;
      if (!_pageController.hasClients || campaigns.length < 2) return;
      final nextPage = (_pageIndex.value + 1) % campaigns.length;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.ease,
      );
    });
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final campaigns = controller.campaigns;
      if (campaigns.isEmpty) return const SizedBox.shrink();

      // Auto-scroll only makes sense with more than one deal; a lone
      // campaign just sits still and still shows its countdown.
      final showIndicator = campaigns.length > 1;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          SizedBox(
            height: 200,
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (i) => _pageIndex.value = i,
              itemCount: campaigns.length,
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
                child: _CampaignCard(campaign: campaigns[i]),
              ),
            ),
          ),
          if (showIndicator) ...[
            const SizedBox(height: 8),
            Center(
              child: Obx(
                () => SmoothIndicator(
                  offset: _pageIndex.value.toDouble(),
                  count: campaigns.length,
                  effect: ExpandingDotsEffect(
                    dotHeight: 6,
                    dotWidth: 6,
                    spacing: 6,
                    activeDotColor: Luxe.gold,
                    dotColor: Theme.of(context).colorScheme.outlineVariant,
                  ),
                  size: Size(Get.width * 0.18, 20),
                ),
              ),
            ),
          ],
        ],
      );
    });
  }
}

class _CampaignCard extends StatelessWidget {
  final PublicCampaignModel campaign;
  const _CampaignCard({required this.campaign});

  @override
  Widget build(BuildContext context) {
    final discountLabel = campaign.discountLabel;

    return LuxeHeroCard(
      backgroundImage: campaign.bannerImage,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(gradient: Luxe.goldGradient, borderRadius: BorderRadius.circular(99)),
                child: Text('MEGA SALE'.tr, style: const TextStyle(color: Luxe.onGold, fontSize: 10.5, letterSpacing: .8, fontWeight: FontWeight.w800)),
              ),
              const Spacer(),
              if (campaign.endDate != null) _CampaignCountdown(endDate: campaign.endDate!),
            ],
          ),
          const Spacer(),
          Text(
            campaign.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontFamily: Luxe.serif, fontSize: 26, height: 1.12, fontWeight: FontWeight.w700, color: Colors.white),
          ),
          if (campaign.description.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(campaign.description, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: Luxe.mutedOnDark)),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              if (campaign.id.isNotEmpty)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 12),
                  child: LuxeButton(
                    key: const Key('shopTheSale'),
                    label: 'Shop the sale'.tr,
                    trailing: Icons.chevron_right_rounded,
                    expand: false,
                    height: 44,
                    onPressed: () => Get.toNamed(Routes.campaignProducts, arguments: {'campaignId': campaign.id, 'name': campaign.name}),
                  ),
                ),
              if (discountLabel != null)
                Text(discountLabel, style: const TextStyle(fontFamily: Luxe.serif, fontSize: 20, fontWeight: FontWeight.w800, color: Luxe.goldLight)),
              if (discountLabel != null && campaign.storeCount > 0) const SizedBox(width: 12),
              if (campaign.storeCount > 0) ...[
                const Icon(Icons.storefront_rounded, size: 14, color: Luxe.mutedOnDark),
                const SizedBox(width: 4),
                Text('${campaign.storeCount} ${'stores'.tr}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Luxe.mutedOnDark)),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Ticks once a second on its own (independent of the carousel's auto-scroll
/// timer) so only the currently-built card pays for the rebuild — PageView
/// disposes off-screen pages by default, so this timer's lifecycle is
/// naturally scoped to "this card is the visible one (or its neighbor)".
class _CampaignCountdown extends StatefulWidget {
  final DateTime endDate;
  const _CampaignCountdown({required this.endDate});

  @override
  State<_CampaignCountdown> createState() => _CampaignCountdownState();
}

class _CampaignCountdownState extends State<_CampaignCountdown> {
  Timer? _ticker;
  late Duration _remaining;

  @override
  void initState() {
    super.initState();
    _remaining = widget.endDate.difference(DateTime.now());
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final next = widget.endDate.difference(DateTime.now());
      setState(() => _remaining = next);
      if (next.isNegative) _ticker?.cancel();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_remaining.isNegative) {
      return Text('Deal ended'.tr, style: const TextStyle(color: Luxe.mutedOnDark, fontSize: 12, fontWeight: FontWeight.w700));
    }

    final days = _remaining.inDays;
    final hours = _remaining.inHours % 24;
    final minutes = _remaining.inMinutes % 60;
    final seconds = _remaining.inSeconds % 60;

    // LTR digits in every locale: a clock reads the same in Urdu.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (days > 0) ...[_digitBox(days), _colon()],
          _digitBox(hours),
          _colon(),
          _digitBox(minutes),
          _colon(),
          _digitBox(seconds),
        ],
      ),
    );
  }

  Widget _digitBox(int value) => Container(
        constraints: const BoxConstraints(minWidth: 30),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .14),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: Colors.white.withValues(alpha: .18)),
        ),
        child: Text(value.toString().padLeft(2, '0'),
            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800, fontFeatures: [FontFeature.tabularFigures()])),
      );

  Widget _colon() => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 2),
        child: Text(':', style: TextStyle(color: Luxe.goldLight, fontWeight: FontWeight.w800)),
      );
}
