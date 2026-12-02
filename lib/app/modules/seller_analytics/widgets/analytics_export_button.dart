import 'package:book_store_app/app/modules/seller/widgets/seller_sheet.dart';
import 'package:book_store_app/app/modules/seller_analytics/controllers/seller_analytics_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AnalyticsExportButton extends StatelessWidget {
  final SellerAnalyticsController controller;
  const AnalyticsExportButton({super.key, required this.controller});

  void _openSheet() {
    Widget row(IconData icon, String label, VoidCallback run) => SellerSectionRow(
          icon: icon,
          title: label,
          onTap: () {
            Get.back();
            run();
          },
        );
    showSellerSheet<void>(
      SellerSheetFrame(
        title: 'Export report',
        children: [
          row(Icons.picture_as_pdf_outlined, 'Full report (PDF)', controller.exportPdf),
          row(Icons.table_chart_outlined, 'Revenue (CSV)', () => controller.exportCsv('revenue')),
          row(Icons.receipt_long_outlined, 'Orders (CSV)', () => controller.exportCsv('orders')),
          row(Icons.inventory_2_outlined, 'Products (CSV)', () => controller.exportCsv('products')),
          row(Icons.people_outline_rounded, 'Customers (CSV)', () => controller.exportCsv('customers')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() => Semantics(
          button: true,
          label: 'Export report',
          child: GestureDetector(
            onTap: controller.isExporting.value ? null : _openSheet,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: Luxe.gold.withValues(alpha: .16), borderRadius: BorderRadius.circular(14)),
              alignment: Alignment.center,
              child: controller.isExporting.value
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.ios_share_rounded, size: 20, color: Luxe.goldDeep),
            ),
          ),
        ));
  }
}
