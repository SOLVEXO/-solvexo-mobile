import 'package:book_store_app/app/modules/edit_seller_product/controllers/edit_seller_product_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EditProductDangerZone extends StatelessWidget {
  final EditSellerProductController controller;

  const EditProductDangerZone({super.key, required this.controller});

  static const _red = Color(0xFFDE4560);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: _red.withValues(alpha: .06), borderRadius: BorderRadius.circular(22), border: Border.all(color: _red.withValues(alpha: .3))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.warning_amber_rounded, size: 18, color: _red),
              const SizedBox(width: 8),
              Text('Danger zone', style: TextStyle(fontFamily: Luxe.serif, fontSize: 17, fontWeight: FontWeight.w600, color: cs.onSurface)),
            ]),
            const SizedBox(height: 8),
            Text('Deleting a product is permanent and cannot be undone.', style: TextStyle(fontSize: 13, height: 1.4, color: cs.onSurfaceVariant)),
            const SizedBox(height: 14),
            Obx(
              () => LuxeButton(
                label: 'Delete Product',
                icon: Icons.delete_outline_rounded,
                style: LuxeButtonStyle.danger,
                height: 48,
                loading: controller.isDeleting.value,
                onPressed: controller.isDeleting.value ? null : () => _confirmDelete(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    final sold = controller.product.sold;
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Delete Product?', style: TextStyle(fontFamily: Luxe.serif, fontWeight: FontWeight.w600)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Are you sure you want to delete "${controller.product.name}"? This action cannot be undone.'),
            if (sold > 0) ...[
              const SizedBox(height: 10),
              Text('This product has $sold past sale${sold == 1 ? '' : 's'}. Past orders keep their record.', style: const TextStyle(color: _red, fontWeight: FontWeight.w600)),
            ],
          ],
        ),
        actions: [
          LuxeButton(label: 'Cancel', expand: false, height: 44, style: LuxeButtonStyle.ghost, onPressed: Get.back),
          LuxeButton(
            label: 'Delete',
            expand: false,
            height: 44,
            style: LuxeButtonStyle.danger,
            onPressed: () {
              Get.back();
              controller.deleteProduct();
            },
          ),
        ],
      ),
    );
  }
}
