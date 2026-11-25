import 'package:book_store_app/app/modules/sub_category/controller/sub_category_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Floating "Filters | Sort" pill (Luxe): a raised surface, two 52 px targets.
class CustomFloatingButton extends StatelessWidget {
  CustomFloatingButton({super.key});
  final controller = Get.find<SubCategoryController>();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      height: 52,
      constraints: const BoxConstraints(maxWidth: 300),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: .7)),
        boxShadow: Luxe.shadowSoft(false),
      ),
      child: IntrinsicWidth(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _item(context, Icons.tune_rounded, 'Filters'.tr),
            VerticalDivider(color: cs.outlineVariant, width: 1, indent: 14, endIndent: 14),
            _item(context, Icons.sort_rounded, 'Sort'.tr),
          ],
        ),
      ),
    );
  }

  // "Sort" and "Filters" intentionally open the same sheet — it has a real
  // "Sort By" section alongside price/rating/education filters.
  Widget _item(BuildContext context, IconData icon, String text) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: text,
      child: GestureDetector(
        onTap: () => controller.openFilterBottomSheet(),
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 20, color: cs.onSurface),
            const SizedBox(width: 8),
            Text(text, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: cs.onSurface)),
          ]),
        ),
      ),
    );
  }
}
