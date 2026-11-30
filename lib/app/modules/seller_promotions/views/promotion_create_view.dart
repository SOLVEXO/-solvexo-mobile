import 'dart:io';
import 'package:book_store_app/app/components/app_image_picker.dart';
import 'package:book_store_app/app/components/common_image_view.dart';
import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/data/models/promotions/promotion_price_breakdown_model.dart';
import 'package:book_store_app/app/data/models/promotions/promotion_request_model.dart';
import 'package:book_store_app/app/modules/seller_promotions/controllers/promotion_create_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

const Map<String, String> _kLinkTypeLabels = {
  'product': 'Product',
  'category': 'Category',
  'external': 'External URL',
  'collection': 'Collection',
};

/// Dedicated pushed screen for submitting a new promotion request. Pushed via
/// a plain `Get.to`; the caller awaits the popped `bool` and refreshes.
class PromotionCreateView extends StatelessWidget {
  // Per-screen controller, intentionally re-put.
  final PromotionCreateController c = Get.put(PromotionCreateController());

  PromotionCreateView({super.key});

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 14);
    return Scaffold(
      appBar: const CustomAppBarTwo(title: 'New Promotion'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          SellerFormSection(
            title: 'Placement',
            child: Obx(() => _ChipSelector(value: c.placement.value, options: kPromotionPlacementLabels, onChanged: c.setPlacement)),
          ),
          gap,
          SellerFormSection(
            title: 'Schedule',
            child: Column(children: [
              Obx(() => _DateTimeField(label: 'Starts', value: c.startAt.value, onPicked: c.setStartAt)),
              const SizedBox(height: 10),
              Obx(() => _DateTimeField(label: 'Ends', value: c.endAt.value, onPicked: c.setEndAt)),
              const SizedBox(height: 10),
              Obx(() => SellerToggleTile(icon: Icons.local_fire_department_outlined, title: 'Peak/holiday pricing', value: c.isPeak.value, onChanged: () => c.togglePeak(!c.isPeak.value))),
              const SizedBox(height: 10),
              Obx(() => _PricePreview(isLoading: c.isPreviewing.value, breakdown: c.priceBreakdown.value)),
            ]),
          ),
          gap,
          SellerFormSection(
            title: 'Creative',
            child: Column(children: [
              Obx(
                () => _ImageSlot(
                  label: 'Main creative (required)',
                  file: c.mainFile.value,
                  onTap: () => AppImagePicker.show(title: 'Promotion Creative', onPicked: c.setMainFile, canRemove: c.mainFile.value != null, onRemove: c.clearMainFile),
                ),
              ),
              const SizedBox(height: 10),
              Obx(
                () => _ImageSlot(
                  label: 'Mobile-optimized creative (optional)',
                  file: c.mobileFile.value,
                  onTap: () => AppImagePicker.show(title: 'Mobile Creative', onPicked: c.setMobileFile, canRemove: c.mobileFile.value != null, onRemove: c.clearMobileFile),
                ),
              ),
            ]),
          ),
          gap,
          SellerFormSection(
            title: 'Call to Action',
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SellerInput(controller: c.ctaLabelCtrl, hintText: 'e.g. Shop Now'),
              gap,
              Obx(() => _ChipSelector(value: c.linkType.value, options: _kLinkTypeLabels, onChanged: c.setLinkType)),
              gap,
              SellerInput(controller: c.linkTargetCtrl, hintText: 'Link target (product/category id or URL)'),
            ]),
          ),
          gap,
          SellerFormSection(
            title: 'Note to Reviewer',
            hint: 'Optional',
            child: SellerInput(controller: c.messageCtrl, hintText: 'Anything the admin reviewing this should know', maxLines: 3, maxLength: 500),
          ),
          const SizedBox(height: 20),
          Obx(
            () => LuxeButton(
              label: 'Submit for Review',
              height: 52,
              loading: c.isSubmitting.value,
              onPressed: c.isSubmitting.value
                  ? null
                  : () async {
                      final ok = await c.submit();
                      if (ok) Get.back(result: true);
                    },
            ),
          ),
        ],
      ),
    );
  }
}

class _ChipSelector extends StatelessWidget {
  final String value;
  final Map<String, String> options;
  final ValueChanged<String> onChanged;
  const _ChipSelector({required this.value, required this.options, required this.onChanged});

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [for (final e in options.entries) LuxeChip(label: e.value, selected: e.key == value, onTap: () => onChanged(e.key))],
      );
}

class _DateTimeField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onPicked;
  const _DateTimeField({required this.label, required this.value, required this.onPicked});

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: value ?? now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !context.mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: value != null ? TimeOfDay.fromDateTime(value!) : TimeOfDay.fromDateTime(now),
    );
    if (time == null) return;

    onPicked(DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: () => _pick(context),
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(17), border: Border.all(color: cs.outlineVariant)),
          child: Row(
            children: [
              const Icon(Icons.calendar_today_outlined, size: 18, color: Luxe.goldDeep),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                    Text(value != null ? DateFormat('MMM d, yyyy · h:mm a').format(value!) : 'Select date & time', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The server's price preview (never computed here).
class _PricePreview extends StatelessWidget {
  final bool isLoading;
  final PromotionPriceBreakdownModel? breakdown;
  const _PricePreview({required this.isLoading, required this.breakdown});

  @override
  Widget build(BuildContext context) {
    final bd = breakdown;
    if (bd == null) {
      if (!isLoading) return const SizedBox.shrink();
      return const Padding(padding: EdgeInsets.all(12), child: Center(child: SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Luxe.goldDeep))));
    }
    return LuxeHeroCard(
      padding: const EdgeInsets.all(16),
      radius: 20,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Estimated Price', style: TextStyle(fontSize: 12, color: Luxe.mutedOnDark, fontWeight: FontWeight.w600)),
                if (bd.festivalName != null && bd.festivalName!.isNotEmpty)
                  Text(bd.festivalName!, style: const TextStyle(fontSize: 12, color: Luxe.mutedOnDark))
                else if (bd.peakMultiplierApplied > 1)
                  const Text('Peak pricing applied', style: TextStyle(fontSize: 12, color: Luxe.mutedOnDark)),
              ],
            ),
          ),
          Text('\$${bd.priceUSD.toStringAsFixed(2)}', style: const TextStyle(fontFamily: Luxe.serif, fontSize: 26, fontWeight: FontWeight.w600, color: Colors.white)),
        ],
      ),
    );
  }
}

class _ImageSlot extends StatelessWidget {
  final String label;
  final File? file;
  final VoidCallback onTap;
  const _ImageSlot({required this.label, required this.file, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(17), border: Border.all(color: cs.outlineVariant)),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: file != null
                    ? CommonImageView(file: file, height: 56, width: 56, fit: BoxFit.cover)
                    : Container(height: 56, width: 56, color: cs.surfaceContainerHighest, child: Icon(Icons.add_photo_alternate_outlined, color: cs.onSurfaceVariant)),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface))),
              Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
