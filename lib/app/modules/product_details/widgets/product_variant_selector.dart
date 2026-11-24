import 'package:book_store_app/app/modules/category/models/product_model.dart';
import 'package:book_store_app/app/modules/product_details/controller/product_detail_controller.dart';
import 'package:book_store_app/app/modules/product_details/widgets/product_section_title.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// One chip row per seller-defined attribute (e.g. Color, Size, Material)
/// plus the selected variant's SKU + stock badge.
class ProductVariantSelector extends StatelessWidget {
  final ProductDetailController controller;
  final ProductModel product;

  const ProductVariantSelector({
    super.key,
    required this.controller,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final variants = controller.variants;
      if (variants.isEmpty) return const SizedBox.shrink();

      final optionValues = product.availableOptionValues;
      if (optionValues.isEmpty) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final entry in optionValues.entries) ...[
            ProductSectionTitle(entry.key),
            SizedBox(height: 8),
            _OptionChipWrap(
              controller: controller,
              name: entry.key,
              values: entry.value,
            ),
            SizedBox(height: 12),
          ],
          _SelectedVariantBadgeRow(controller: controller),
        ],
      );
    });
  }
}

// ─── Attribute value chip wrap ──────────────────────────────────────────────

class _OptionChipWrap extends StatelessWidget {
  final ProductDetailController controller;
  final String name;
  final List<String> values;

  const _OptionChipWrap({
    required this.controller,
    required this.name,
    required this.values,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final selectedValue = controller.selectedOptions[name];
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: values.map((value) {
          final available = controller.isOptionValueAvailable(name, value);
          return Opacity(
            opacity: available ? 1 : .4,
            child: LuxeChip(
              label: value,
              selected: selectedValue == value,
              onTap: available ? () => controller.selectOption(name, value) : null,
            ),
          );
        }).toList(),
      );
    });
  }
}

// ─── Selected variant SKU + stock badge ─────────────────────────────────────

class _SelectedVariantBadgeRow extends StatelessWidget {
  final ProductDetailController controller;
  const _SelectedVariantBadgeRow({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final v = controller.selectedVariant.value;
      if (v == null) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            LuxeBadge('SKU: ${v.sku}', tone: LuxeTone.muted),
            if (controller.isLoadingVariant.value)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Luxe.gold)),
              )
            else
              LuxeBadge(
                v.isUnlimited
                    ? '∞ ${'Unlimited'.tr}'
                    : v.isInStock
                        ? '${v.stock} ${'in stock'.tr}'
                        : 'Out of stock'.tr,
                tone: v.isInStock ? LuxeTone.ok : LuxeTone.bad,
              ),
          ],
        ),
      );
    });
  }
}
