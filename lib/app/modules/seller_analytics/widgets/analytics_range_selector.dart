import 'package:book_store_app/app/modules/seller/widgets/seller_sheet.dart';
import 'package:book_store_app/app/modules/seller_analytics/controllers/seller_analytics_controller.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AnalyticsRangeSelector extends StatelessWidget {
  final SellerAnalyticsController controller;
  const AnalyticsRangeSelector({super.key, required this.controller});

  void _openSheet() {
    showSellerSheet<void>(
      SellerSheetFrame(
        title: 'Select range',
        children: [
          Obx(() => Column(
                children: [
                  for (final e in kAnalyticsRangeLabels.entries)
                    SellerSectionRow(
                      icon: controller.range.value == e.key ? Icons.check_circle_rounded : Icons.circle_outlined,
                      title: e.value,
                      onTap: () {
                        controller.changeRange(e.key);
                        Get.back();
                      },
                    ),
                ],
              )),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Obx(() => Semantics(
          button: true,
          label: 'Select range',
          child: GestureDetector(
            onTap: _openSheet,
            behavior: HitTestBehavior.opaque,
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(border: Border.all(color: cs.outlineVariant), borderRadius: BorderRadius.circular(14)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(kAnalyticsRangeLabels[controller.range.value] ?? controller.range.value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurface)),
                const SizedBox(width: 4),
                Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: cs.onSurfaceVariant),
              ]),
            ),
          ),
        ));
  }
}
