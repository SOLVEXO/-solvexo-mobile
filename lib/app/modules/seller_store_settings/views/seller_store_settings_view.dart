import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/modules/seller/widgets/screen_states.dart';
import 'package:book_store_app/app/modules/seller_store_settings/controllers/seller_store_settings_controller.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/utils/money.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Store settings (English, seller panel; checklist #15).
class SellerStoreSettingsView extends GetView<SellerStoreSettingsController> {
  const SellerStoreSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() => PopScope(
          canPop: !controller.dirty.value,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            final leave = await Get.dialog<bool>(AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: const Text('Discard changes?', style: TextStyle(fontFamily: Luxe.serif, fontWeight: FontWeight.w600)),
              content: const Text('Your settings are not saved.'),
              actions: [
                LuxeButton(label: 'Keep editing', expand: false, height: 44, style: LuxeButtonStyle.ghost, onPressed: () => Get.back(result: false)),
                LuxeButton(label: 'Discard', expand: false, height: 44, onPressed: () => Get.back(result: true)),
              ],
            ));
            if (leave == true) {
              controller.discard();
              Get.back();
            }
          },
          child: Scaffold(
            appBar: const CustomAppBarTwo(title: 'Store settings'),
            body: controller.isLoading.value
                ? const ListSkeleton(rows: 6, rowHeight: 64)
                : controller.failed.value
                    ? ErrorRetry(message: 'Could not load your store settings.', onRetry: controller.load)
                    : _form(context),
            bottomNavigationBar: controller.isLoading.value || controller.failed.value ? null : _saveBar(context),
          ),
        ));
  }

  Widget _saveBar(BuildContext context) => SellerSaveBar(
        label: 'Save',
        busy: controller.saving.value,
        onPressed: controller.dirty.value ? controller.save : null,
        secondaryLabel: controller.dirty.value ? 'Discard' : null,
        onSecondary: controller.discard,
        hint: controller.dirty.value ? 'You have unsaved changes.' : null,
      );

  Widget _form(BuildContext context) {
    final c = controller;
    final e = c.errors;
    final sym = Money.symbol(c.currency);
    const gap = SizedBox(height: 14);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        SellerFormSection(
          title: 'What you sell',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SellerCheckRow(key: const Key('typePhysical'), label: 'Physical products', value: c.physical.value, onChanged: () {
              c.physical.value = !c.physical.value;
              c.touch();
            }),
            SellerCheckRow(key: const Key('typeDigital'), label: 'Digital downloads and courses', value: c.digital.value, onChanged: () {
              c.digital.value = !c.digital.value;
              c.touch();
            }),
            if (e['types'] != null) _ErrorText(e['types']!),
            const SizedBox(height: 8),
            SellerToggleTile(
              key: const Key('codToggle'),
              icon: Icons.payments_outlined,
              title: 'Cash on delivery',
              subtitle: 'Buyers can pay cash for physical orders.',
              value: c.cod.value,
              onChanged: () {
                c.cod.value = !c.cod.value;
                c.touch();
              },
            ),
          ]),
        ),
        gap,
        SellerFormSection(
          title: 'Shipping',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _field(c.city, 'Ships from (city)', error: e['city']),
            gap,
            _Province(controller: c, error: e['province']),
            gap,
            _field(c.dispatchDays, 'Dispatch time (days, 1 to 7)', error: e['dispatchDays'], number: true),
            gap,
            Text('Delivery time after dispatch', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface)),
            for (final r in SellerStoreSettingsController.routeLabels.entries) ...[
              const SizedBox(height: 10),
              Text(r.value, style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant)),
              const SizedBox(height: 6),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: _field(c.days[r.key]!.$1, 'Min days', number: true)),
                const SizedBox(width: 10),
                Expanded(child: _field(c.days[r.key]!.$2, 'Max days', number: true)),
              ]),
              if (e['days_${r.key}'] != null) _ErrorText(e['days_${r.key}']!),
            ],
            gap,
            SellerToggleTile(
              key: const Key('deliveryFeeToggle'),
              icon: Icons.local_shipping_outlined,
              title: 'Charge my own delivery fee',
              subtitle: 'Off: Edudeen delivery rates apply.',
              value: c.deliveryFeeOn.value,
              onChanged: () {
                c.deliveryFeeOn.value = !c.deliveryFeeOn.value;
                c.touch();
              },
            ),
            if (c.deliveryFeeOn.value) ...[
              gap,
              _field(c.deliveryFee, 'Delivery fee ($sym)', error: e['deliveryFee'], number: true),
              gap,
              _field(c.freeOver, 'Free delivery over, optional ($sym)', error: e['freeOver'], number: true),
            ],
            gap,
            SellerToggleTile(
              key: const Key('giftWrapToggle'),
              icon: Icons.card_giftcard_rounded,
              title: 'Offer gift wrap',
              value: c.giftWrapOn.value,
              onChanged: () {
                c.giftWrapOn.value = !c.giftWrapOn.value;
                c.touch();
              },
            ),
            if (c.giftWrapOn.value) ...[gap, _field(c.giftWrapFee, 'Gift wrap charge ($sym)', error: e['giftWrapFee'], number: true)],
            gap,
            SellerSectionRow(icon: Icons.map_outlined, title: 'Shipping zones', subtitle: 'Where Edudeen delivers (read-only)', onTap: () => Get.toNamed(Routes.sellerShipping)),
          ]),
        ),
        gap,
        SellerFormSection(
          title: 'Returns',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SellerToggleTile(
              key: const Key('returnsToggle'),
              icon: Icons.undo_rounded,
              title: 'Accept returns',
              value: c.returnsAccepted.value,
              onChanged: () {
                c.returnsAccepted.value = !c.returnsAccepted.value;
                c.touch();
              },
            ),
            if (c.returnsAccepted.value) ...[gap, _field(c.returnWindow, 'Return window (days, 0 to 90)', error: e['returnWindow'], number: true)],
            gap,
            _field(c.returnNote, 'Return policy note (physical)', error: e['returnNote'], maxLength: 300, lines: 3),
            gap,
            _field(c.digitalNote, 'Return policy note (digital)', error: e['digitalNote'], maxLength: 300, lines: 3),
          ]),
        ),
      ],
    );
  }

  Widget _field(TextEditingController t, String label, {String? error, bool number = false, int? maxLength, int lines = 1}) => LuxeField(
        label: label,
        controller: t,
        keyboardType: number ? const TextInputType.numberWithOptions(decimal: true) : (lines > 1 ? TextInputType.multiline : null),
        maxLength: maxLength,
        maxLines: lines,
        errorText: error,
      );
}

class _Province extends StatelessWidget {
  const _Province({required this.controller, required this.error});
  final SellerStoreSettingsController controller;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    OutlineInputBorder b(Color c, [double w = 1]) => OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: BorderSide(color: c, width: w));
    return DropdownButtonFormField<String?>(
      key: const Key('province'),
      initialValue: controller.province.value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Province',
        errorText: error,
        filled: true,
        fillColor: cs.surface,
        constraints: const BoxConstraints(minHeight: 52),
        border: b(cs.outlineVariant),
        enabledBorder: b(cs.outlineVariant),
        focusedBorder: b(Luxe.gold, 1.6),
        errorBorder: b(cs.error),
        floatingLabelStyle: const TextStyle(color: Luxe.goldDeep, fontWeight: FontWeight.w600),
      ),
      items: [
        const DropdownMenuItem<String?>(value: null, child: Text('Not set')),
        for (final p in SellerStoreSettingsController.provinces) DropdownMenuItem<String?>(value: p, child: Text(p)),
      ],
      onChanged: (v) {
        controller.province.value = v;
        controller.touch();
      },
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 4),
        child: Text(text, style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12, fontWeight: FontWeight.w500)),
      );
}
