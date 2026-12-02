import 'package:book_store_app/app/modules/seller_store_profile/controllers/seller_store_profile_controller.dart';
import 'package:book_store_app/app/modules/seller_onboarding/controllers/seller_onboarding_controller.dart';
import 'package:book_store_app/app/modules/seller/widgets/seller_sheet.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StoreEditFormCard extends StatelessWidget {
  final SellerStoreProfileController c;
  const StoreEditFormCard({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return LuxeSurface(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: c.nameCtrl,
            builder: (_, v, __) => LuxeField(
              label: 'Store name *',
              controller: c.nameCtrl,
              errorText: v.text.trim().isEmpty ? 'Enter a store name.' : null,
            ),
          ),
          const SizedBox(height: 14),
          LuxeField(
            label: 'Store description (optional)',
            controller: c.descCtrl,
            maxLines: 4,
          ),
          const SizedBox(height: 16),
          Text(
            'Category',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Obx(
            () => StoreDropdown(
              value: c.editCategory.value,
              options: c.mainCategories.map((cat) => cat.name).toList(),
              onSelect: c.pickCategory,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'What you sell *',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Obx(
            () => Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final d in kWhatYouSell)
                  LuxeChip(
                    label: '${d.emoji} ${d.name}',
                    selected: c.editProductTypes.contains(d.option),
                    onTap: () => c.toggleProductType(d.option),
                  ),
              ],
            ),
          ),
          Obx(
            () => c.editProductTypes.isEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      'Pick at least one.',
                      style: TextStyle(fontSize: 12, color: cs.error),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

/// Category picker: a field that opens a Luxe sheet of options.
class StoreDropdown extends StatelessWidget {
  final String value;
  final List<String> options;
  final ValueChanged<String> onSelect;

  const StoreDropdown({
    super.key,
    required this.value,
    required this.options,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SellerPickerField(
      text: value,
      placeholder: 'Select a category',
      onTap: () => showSellerSheet<void>(
        SellerSheetFrame(
          title: 'Category',
          children: [
            for (final o in options)
              SellerSectionRow(
                icon: o == value
                    ? Icons.check_circle_rounded
                    : Icons.circle_outlined,
                title: o,
                onTap: () {
                  onSelect(o);
                  Get.back();
                },
              ),
          ],
        ),
      ),
    );
  }
}
