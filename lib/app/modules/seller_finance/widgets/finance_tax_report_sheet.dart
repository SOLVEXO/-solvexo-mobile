import 'package:book_store_app/app/data/models/finance/tax_report_model.dart';
import 'package:book_store_app/app/modules/seller/widgets/seller_sheet.dart';
import 'package:book_store_app/app/modules/seller_finance/controllers/seller_finance_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Form to generate a new tax report for a year/period
/// (`POST .../tax-reports/generate`).
class FinanceGenerateTaxReportSheet extends StatefulWidget {
  final SellerFinanceController controller;
  const FinanceGenerateTaxReportSheet({super.key, required this.controller});

  static void show(BuildContext context, SellerFinanceController controller) {
    showSellerSheet<void>(FinanceGenerateTaxReportSheet(controller: controller));
  }

  @override
  State<FinanceGenerateTaxReportSheet> createState() => _FinanceGenerateTaxReportSheetState();
}

class _FinanceGenerateTaxReportSheetState extends State<FinanceGenerateTaxReportSheet> {
  static const _periods = ['q1', 'q2', 'q3', 'q4', 'annual'];
  late final TextEditingController _yearCtrl;
  String _period = 'q1';

  @override
  void initState() {
    super.initState();
    _yearCtrl = TextEditingController(text: DateTime.now().year.toString());
  }

  @override
  void dispose() {
    _yearCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final year = int.tryParse(_yearCtrl.text.trim());
    if (year == null) {
      Get.snackbar('Invalid year', 'Enter a valid year.', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    final ok = await widget.controller.generateTaxReport(year: year, period: _period, currency: widget.controller.selectedCurrency.value);
    if (ok && mounted) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return SellerSheetFrame(
      title: 'Generate Tax Report',
      children: [
        LuxeField(label: 'Year', controller: _yearCtrl, keyboardType: TextInputType.number),
        const SizedBox(height: 14),
        Text('Period', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final p in _periods) LuxeChip(label: p == 'annual' ? 'Annual' : p.toUpperCase(), selected: _period == p, onTap: () => setState(() => _period = p))],
        ),
        const SizedBox(height: 18),
        Obx(() => LuxeButton(
              label: 'Generate',
              height: 52,
              loading: widget.controller.isGeneratingTaxReport.value,
              onPressed: widget.controller.isGeneratingTaxReport.value ? null : _submit,
            )),
      ],
    );
  }
}

/// Shows the aggregated figures behind a generated tax report. There is no
/// PDF generation implemented on the backend (`TaxReport.pdfUrl` is always
/// null today), so this dialog is the only way to see report contents —
/// per house rule, don't render a fake "download" for a file that doesn't exist.
void showTaxReportDetailDialog(BuildContext context, TaxReportModel report) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(report.periodLabel, style: const TextStyle(fontFamily: Luxe.serif, fontWeight: FontWeight.w600)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ReportRow(label: 'Total Revenue', value: report.amountLabel(report.totalRevenue)),
          _ReportRow(label: 'Total Fees', value: report.amountLabel(report.totalFees)),
          _ReportRow(label: 'Total Refunds', value: report.amountLabel(report.totalRefunds)),
          _ReportRow(label: 'Total Paid Out', value: report.amountLabel(report.totalPayouts)),
          _ReportRow(label: 'Net Revenue', value: report.amountLabel(report.netRevenue)),
          _ReportRow(label: 'Estimated Tax', value: report.amountLabel(report.estimatedTax)),
          const SizedBox(height: 4),
          Text('${report.transactionCount} transactions', style: TextStyle(fontSize: 12, color: Theme.of(ctx).colorScheme.onSurfaceVariant)),
        ],
      ),
      actions: [LuxeButton(label: 'Close', expand: false, height: 44, style: LuxeButtonStyle.ghost, onPressed: () => Navigator.pop(ctx))],
    ),
  );
}

class _ReportRow extends StatelessWidget {
  final String label;
  final String value;
  const _ReportRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant))),
          const SizedBox(width: 8),
          Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: cs.onSurface)),
        ],
      ),
    );
  }
}
