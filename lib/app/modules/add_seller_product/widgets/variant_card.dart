import 'package:book_store_app/app/data/models/common_models/variant_entry.dart';
import 'package:book_store_app/app/modules/add_seller_product/widgets/shared_form_widgets.dart';
import 'package:book_store_app/app/modules/seller/widgets/store_currency_prefix.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/app/modules/seller/utils/product_limits.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// One variant's editable fields — reused by both the Add Product and Edit
/// Product screens so variant authoring stays identical in both places.
class VariantCard extends StatelessWidget {
  final int index;
  final VariantEntry entry;
  final bool canRemove;
  final VoidCallback onRemove;
  final VoidCallback onSetDefault;
  final VoidCallback onAddImage;
  final void Function(int imageIndex) onRemoveImage;

  const VariantCard({
    super.key,
    required this.index,
    required this.entry,
    required this.canRemove,
    required this.onRemove,
    required this.onSetDefault,
    required this.onAddImage,
    required this.onRemoveImage,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    const gap = SizedBox(height: 14);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header: title, default chip, delete ─────────────────────
          Row(
            children: [
              Text('Variant ${index + 1}', style: TextStyle(fontFamily: Luxe.serif, fontSize: 16, fontWeight: FontWeight.w600, color: cs.onSurface)),
              const SizedBox(width: 10),
              Obx(() => entry.isDefault.value
                  ? const LuxeBadge('Default', tone: LuxeTone.gold)
                  : GestureDetector(
                      onTap: onSetDefault,
                      behavior: HitTestBehavior.opaque,
                      child: const SizedBox(height: 44, child: Center(child: LuxeBadge('Set as default', tone: LuxeTone.muted)))),
                  ),
              const Spacer(),
              if (canRemove)
                Semantics(
                  button: true,
                  label: 'Remove variant',
                  child: GestureDetector(
                    onTap: onRemove,
                    behavior: HitTestBehavior.opaque,
                    child: const SizedBox(width: 44, height: 44, child: Icon(Icons.delete_outline_rounded, color: Color(0xFFDE4560), size: 22)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),

          // ── Price + Compare At Price ─────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: FormFieldSection(
                  label: 'Price',
                  required: true,
                  child: SellerInput(
                    controller: entry.priceCtrl,
                    hintText: '0.00',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    prefixIcon: const StoreCurrencyPrefix(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FormFieldSection(
                  label: 'Compare At',
                  child: SellerInput(
                    controller: entry.compareAtPriceCtrl,
                    hintText: '0.00',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    prefixIcon: const StoreCurrencyPrefix(),
                  ),
                ),
              ),
            ],
          ),
          gap,

          // ── Stock + Unlimited ─────────────────────────────────────────
          Obx(() => FormFieldSection(
                label: 'Stock',
                child: entry.unlimitedStock.value
                    ? const UnlimitedStockPlaceholder()
                    : SellerInput(controller: entry.stockCtrl, hintText: '0', keyboardType: TextInputType.number),
              )),
          const SizedBox(height: 4),
          UnlimitedStockToggle(value: entry.unlimitedStock),
          gap,

          // ── Shipping Weight ───────────────────────────────────────────
          Obx(() => FormFieldSection(
                label: 'Shipping Weight',
                required: true,
                hint: '1 g to 50 kg, e.g. 0.5 kg or 500 g',
                error: entry.weightError.value,
                child: SellerInput(
                  controller: entry.shippingWeightCtrl,
                  hintText: 'e.g. 0.5 kg',
                  onChanged: (_) => entry.weightError.value = null,
                ),
              )),
          gap,

          // ── Variant images ────────────────────────────────────────────
          ImagesSection(
            label: 'Variant Images',
            hint: 'Up to $kMaxProductImages — falls back to the product photos if left empty',
            images: entry.images,
            isUploading: entry.isUploadingImage,
            onAdd: onAddImage,
            onRemove: onRemoveImage,
          ),
          gap,

          // ── Attribute rows (e.g. Color: Red) ─────────────────────────
          FormFieldSection(
            label: 'Attributes',
            hint: 'e.g. Color / Red — leave empty for a single, option-less variant',
            child: Obx(() => Column(
                  children: [
                    ...List.generate(entry.options.length, (i) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(child: SellerInput(controller: entry.options[i].nameCtrl, hintText: 'Name (e.g. Color)')),
                              const SizedBox(width: 8),
                              Expanded(child: SellerInput(controller: entry.options[i].valueCtrl, hintText: 'Value (e.g. Red)')),
                              Semantics(
                                button: true,
                                label: 'Remove attribute',
                                child: GestureDetector(
                                  onTap: () => entry.removeOption(i),
                                  behavior: HitTestBehavior.opaque,
                                  child: const SizedBox(width: 44, height: 44, child: Icon(Icons.close_rounded, size: 18, color: Color(0xFFDE4560))),
                                ),
                              ),
                            ],
                          ),
                        )),
                    SellerAddButton(label: 'Add attribute', onTap: entry.addOption),
                  ],
                )),
          ),
        ],
      ),
    );
  }
}
