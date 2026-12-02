import 'package:book_store_app/app/modules/seller_finance/controllers/seller_finance_controller.dart';
import 'package:book_store_app/app/modules/seller_finance/widgets/finance_earnings_sections.dart';
import 'package:book_store_app/app/modules/seller_finance/widgets/finance_payout_methods_sheet.dart';
import 'package:book_store_app/app/modules/seller_finance/widgets/finance_schedule_sheet.dart';
import 'package:book_store_app/app/modules/seller_finance/widgets/finance_tax_report_sheet.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Small round 44 px icon button used in section headers.

class FinancePayoutSchedule extends StatelessWidget {
  final SellerFinanceController controller;
  const FinancePayoutSchedule({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return FinanceSection(
      title: 'Payout Schedule',
      child: Obx(() => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _InfoRow(label: 'Frequency', value: controller.payoutFrequency),
              _InfoRow(label: 'Method', value: controller.paymentMethod),
              _InfoRow(label: 'Currency', value: controller.payoutCurrency),
              _InfoRow(label: 'Minimum', value: controller.payoutMinimum, isLast: true),
              const SizedBox(height: 14),
              LuxeButton(label: 'Edit schedule', icon: Icons.edit_outlined, style: LuxeButtonStyle.ghost, height: 48, onPressed: () => FinanceScheduleSheet.show(context, controller)),
              const SizedBox(height: 8),
              LuxeButton(label: 'Manage Payout Methods', icon: Icons.account_balance_rounded, style: LuxeButtonStyle.ghost, height: 48, onPressed: () => FinancePayoutMethodsSheet.show(context, controller)),
            ],
          )),
    );
  }
}

class FinanceFeeBreakdown extends StatelessWidget {
  final SellerFinanceController controller;
  const FinanceFeeBreakdown({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final items = controller.feeItems;
      return FinanceSection(
        title: 'Fee Breakdown',
        child: Column(
          children: List.generate(items.length, (i) {
            final item = items[i];
            final free = item.value.toLowerCase() == 'free' || item.value.toLowerCase() == 'included';
            return _InfoRow(label: item.key, value: item.value, badgeTone: free ? LuxeTone.ok : null, isLast: i == items.length - 1);
          }),
        ),
      );
    });
  }
}

class FinanceTaxReports extends StatelessWidget {
  final SellerFinanceController controller;
  const FinanceTaxReports({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return FinanceSection(
      title: 'Tax Reports',
      child: Obx(() {
        if (controller.isLoadingTaxReports.value && controller.taxReports.isEmpty) {
          return const Padding(padding: EdgeInsets.symmetric(vertical: 20), child: Center(child: CircularProgressIndicator(strokeWidth: 2, color: Luxe.goldDeep)));
        }
        final reports = controller.taxReports;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (reports.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text('No tax reports yet. Generate one for a quarter or year.', style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant)),
              ),
            for (var i = 0; i < reports.length; i++) ...[
              GestureDetector(
                onTap: () => showTaxReportDetailDialog(context, reports[i]),
                behavior: HitTestBehavior.opaque,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Row(children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(color: Luxe.gold.withValues(alpha: .16), borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.description_outlined, size: 18, color: Luxe.goldDeep),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(reports[i].periodLabel, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface)),
                        Text(reports[i].rangeLabel, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                      ]),
                    ),
                    const LuxeBadge('View', tone: LuxeTone.gold),
                  ]),
                ),
              ),
              if (i < reports.length - 1) Divider(height: 1, color: cs.outlineVariant.withValues(alpha: .6)),
            ],
            const SizedBox(height: 6),
            LuxeButton(label: 'Generate report', icon: Icons.add_rounded, style: LuxeButtonStyle.ghost, height: 48, onPressed: () => FinanceGenerateTaxReportSheet.show(context, controller)),
          ],
        );
      }),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLast;
  final LuxeTone? badgeTone;

  const _InfoRow({required this.label, required this.value, this.isLast = false, this.badgeTone});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: Text(label, style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant))),
              const SizedBox(width: 10),
              Expanded(
                flex: 3,
                child: badgeTone != null
                    ? Align(alignment: AlignmentDirectional.centerEnd, child: LuxeBadge(value, tone: badgeTone!))
                    : Text(value, textAlign: TextAlign.end, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface)),
              ),
            ],
          ),
        ),
        if (!isLast) Divider(height: 1, color: cs.outlineVariant.withValues(alpha: .6)),
      ],
    );
  }
}
