import 'package:book_store_app/app/components/custom_confirm_dialog.dart';
import 'package:book_store_app/app/modules/add_seller_product/controllers/add_seller_product_controller.dart';
import 'package:book_store_app/app/modules/seller/widgets/seller_sheet.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Optional subcategory picker for the add-product flow — select one of the
/// store's main-category subcategories, or add a new one on the fly. Main
/// categories stay admin-only; this only ever nests one level under the
/// store's existing main category (enforced server-side too).
class SubcategoryPickerSheet extends StatelessWidget {
  final AddSellerProductController controller;
  const SubcategoryPickerSheet({super.key, required this.controller});

  static void show(BuildContext context, AddSellerProductController controller) {
    showSellerSheet<void>(SubcategoryPickerSheet(controller: controller));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: cs.outlineVariant, borderRadius: BorderRadius.circular(2))),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                Expanded(child: Text('Subcategory', style: TextStyle(fontFamily: Luxe.serif, fontSize: 20, fontWeight: FontWeight.w600, color: cs.onSurface))),
                Text('(optional)', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
              ],
            ),
          ),
          Divider(height: 1, color: cs.outlineVariant),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.4),
            child: Obx(() {
              if (controller.isLoadingSubcategories.value) {
                return const Padding(padding: EdgeInsets.symmetric(vertical: 28), child: Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Luxe.goldDeep))));
              }
              final items = controller.subcategories;
              return ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _row(label: 'None', selected: controller.selectedSubCategoryId.value == null, onTap: () {
                    controller.selectSubCategory(null);
                    Get.back();
                  }),
                  for (final c in items)
                    _row(label: c.name, selected: controller.selectedSubCategoryId.value == c.id, onTap: () {
                      controller.selectSubCategory(c.id);
                      Get.back();
                    }),
                ],
              );
            }),
          ),
          Divider(height: 1, color: cs.outlineVariant),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: LuxeButton(label: 'Add New Subcategory', icon: Icons.add_circle_outline_rounded, style: LuxeButtonStyle.ghost, height: 48, onPressed: () => _showAddDialog(context)),
          ),
        ],
      ),
    );
  }

  Widget _row({required String label, required bool selected, required VoidCallback onTap}) {
    return ListTile(
      minTileHeight: 48,
      title: Text(label, style: TextStyle(fontSize: 15, fontWeight: selected ? FontWeight.w700 : FontWeight.w500, color: selected ? Luxe.goldDeep : null)),
      trailing: selected ? const Icon(Icons.check_rounded, color: Luxe.goldDeep, size: 20) : null,
      onTap: onTap,
    );
  }

  void _showAddDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    CustomConfirmDialog.show(
      context,
      title: 'Add Subcategory',
      confirmLabel: 'Add',
      contentBuilder: (_) => SellerInput(controller: nameCtrl, hintText: 'e.g. Wireless Headphones'),
      onConfirm: () async {
        final name = nameCtrl.text.trim();
        if (name.isEmpty) return;
        final created = await controller.createSubcategory(name);
        // Close the picker sheet too once a new subcategory is created and
        // auto-selected — nothing left to pick.
        if (created != null) Get.back();
      },
    );
  }
}
