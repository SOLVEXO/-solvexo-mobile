import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/components/custom_confirm_dialog.dart';
import 'package:book_store_app/app/components/custom_refresh_wrapper.dart';
import 'package:book_store_app/app/data/models/store_banner/store_banner_model.dart';
import 'package:book_store_app/app/modules/seller/widgets/screen_states.dart';
import 'package:book_store_app/app/modules/seller_store_banners/controllers/seller_store_banners_controller.dart';
import 'package:book_store_app/app/modules/seller_store_banners/widgets/store_banner_card.dart';
import 'package:book_store_app/app/modules/seller_store_banners/widgets/store_banner_form_sheet.dart';
import 'package:book_store_app/app/modules/seller_store_banners/widgets/store_banner_timeline_sheet.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/utils/toast_util.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SellerStoreBannersView extends StatelessWidget {
  SellerStoreBannersView({super.key});

  final SellerStoreBannersController c = Get.put(SellerStoreBannersController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBarTwo(title: 'Store Banners'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Obx(() => LuxeButton(
                  key: const Key('newBanner'),
                  label: 'New Banner (${c.slotsUsed}/${SellerStoreBannersController.maxSlides})',
                  icon: Icons.add_rounded,
                  height: 52,
                  style: c.slotsFull ? LuxeButtonStyle.ghost : LuxeButtonStyle.gold,
                  // 4 active/scheduled slides max (backend 5adba44).
                  onPressed: c.slotsFull
                      ? () => ToastUtil.showToast('${c.slotsUsed} of ${SellerStoreBannersController.maxSlides} slides are live. '
                          'Pause or delete one to add another.')
                      : () => StoreBannerFormSheet.show(context, c),
                )),
          ),
          Expanded(
            child: Obx(() {
              if (c.isLoading.value) return const ListSkeleton(rows: 3, rowHeight: 100);

              if (c.loadFailed.value) {
                return ErrorRetry(message: 'Could not load your banners.', onRetry: c.refreshData);
              }

              if (c.banners.isEmpty) {
                return const EmptyMessage(
                  icon: Icons.view_carousel_outlined,
                  title: 'No storefront banners yet',
                  body: 'Create a hero banner to showcase promotions on your storefront.',
                );
              }

              return CustomRefreshWrapper(
                onRefresh: c.refreshData,
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 48),
                  itemCount: c.banners.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final banner = c.banners[i];
                    return StoreBannerCard(
                      banner: banner,
                      onEdit: () => StoreBannerFormSheet.show(context, c, existing: banner),
                      onDelete: () => _confirmDelete(context, banner),
                      onPause: () => c.pauseBanner(banner),
                      onResume: () => c.resumeBanner(banner),
                      onTimeline: () => StoreBannerTimelineSheet.show(context, c, banner.id),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, StoreBannerModel banner) {
    CustomConfirmDialog.show(
      context,
      title: 'Delete this banner?',
      message: 'This will permanently remove the banner from your storefront carousel.',
      confirmLabel: 'Delete',
      confirmColor: const Color(0xFFDE4560),
      onConfirm: () => c.deleteBanner(banner),
    );
  }
}
