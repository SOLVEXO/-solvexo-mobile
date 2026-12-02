import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/modules/seller/widgets/screen_states.dart';
import 'package:book_store_app/app/modules/seller_store_settings/controllers/seller_shipping_controller.dart';
import 'package:book_store_app/app/modules/seller_store_settings/controllers/seller_store_settings_controller.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/utils/money.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Shipping: Edudeen's zones (read-only) and the store's delivery days.
class SellerShippingView extends GetView<SellerShippingController> {
  const SellerShippingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBarTwo(title: 'Shipping'),
      body: Obx(() {
        if (controller.isLoading.value) return const ListSkeleton(rows: 4, rowHeight: 110);
        if (controller.failed.value) return ErrorRetry(message: 'Could not load shipping.', onRetry: controller.load);
        final s = controller.settings.value;
        final cs = Theme.of(context).colorScheme;
        return RefreshIndicator(
          color: Luxe.goldDeep,
          onRefresh: controller.load,
          child: ListView(physics: const AlwaysScrollableScrollPhysics(), padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
            SellerFormSection(
              title: 'Your delivery times',
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (s == null || (s.deliveryDays.isEmpty && s.dispatchDays == null))
                  Text('Not set yet.', style: TextStyle(color: cs.onSurfaceVariant))
                else ...[
                  if (s.dispatchDays != null) _row(context, 'Dispatch', 'within ${s.dispatchDays} day${s.dispatchDays == 1 ? '' : 's'}'),
                  for (final r in SellerStoreSettingsController.routeLabels.entries)
                    if (s.deliveryDays[r.key] != null) _row(context, r.value, '${s.deliveryDays[r.key]!.min}–${s.deliveryDays[r.key]!.max} days'),
                ],
                const SizedBox(height: 12),
                LuxeButton(label: 'Edit in Store settings', style: LuxeButtonStyle.ghost, height: 48, onPressed: () => Get.toNamed(Routes.sellerStoreSettings)),
              ]),
            ),
            const SizedBox(height: 14),
            SellerFormSection(
              title: 'Shipping zones',
              hint: 'Set by Edudeen. Physical orders can be delivered to these areas.',
              child: controller.zones.isEmpty
                  ? const EmptyMessage(icon: Icons.local_shipping_outlined, title: 'No shipping zones yet', body: 'Edudeen has not set delivery zones. Your own delivery settings apply.')
                  : Column(children: [
                      for (final z in controller.zones)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          minTileHeight: 56,
                          leading: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(color: Luxe.gold.withValues(alpha: .16), borderRadius: BorderRadius.circular(12)),
                            child: const Icon(Icons.place_outlined, size: 19, color: Luxe.goldDeep),
                          ),
                          title: Text(z.place.isEmpty ? '—' : z.place, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text([
                            if (z.price != null) Money.format(z.price, s?.currency),
                            if ((z.estimate ?? '').isNotEmpty) z.estimate!,
                            if (z.status.isNotEmpty && z.status != 'active') z.status,
                          ].join(' · ')),
                        ),
                    ]),
            ),
          ]),
        );
      }),
    );
  }

  Widget _row(BuildContext context, String label, String value) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Expanded(child: Text(label, style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant))),
        Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface)),
      ]),
    );
  }
}
