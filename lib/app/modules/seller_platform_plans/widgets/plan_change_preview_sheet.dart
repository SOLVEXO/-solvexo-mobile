import 'package:book_store_app/app/data/repositories/platform_plans_repository.dart';
import 'package:book_store_app/app/modules/seller/widgets/seller_sheet.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Dry-run pricing summary shown before a seller commits to switching their
/// platform plan/billing interval. The seller only triggers `changePlan` (via
/// [onConfirm]) after reviewing the amount-due/credit figures that
/// `POST .../preview-change-plan` returns; the app never computes them.
class PlanChangePreviewSheet extends StatelessWidget {
  final PlatformPlanPreviewResult preview;
  final VoidCallback onConfirm;

  const PlanChangePreviewSheet({super.key, required this.preview, required this.onConfirm});

  static void show({required PlatformPlanPreviewResult preview, required VoidCallback onConfirm}) {
    showSellerSheet(PlanChangePreviewSheet(preview: preview, onConfirm: onConfirm));
  }

  LuxeTone get _tone => switch (preview.direction) {
        'upgrade' => LuxeTone.ok,
        'downgrade' => LuxeTone.warn,
        _ => LuxeTone.muted,
      };

  String get _directionLabel => switch (preview.direction) {
        'upgrade' => 'Upgrade',
        'downgrade' => 'Downgrade',
        _ => 'Billing change',
      };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SellerSheetFrame(
      title: 'Confirm plan change',
      children: [
        Align(alignment: Alignment.centerLeft, child: LuxeBadge(_directionLabel, tone: _tone)),
        const SizedBox(height: 12),
        _row(cs, 'Current plan', preview.currentPlanName),
        _row(cs, 'New plan', preview.newPlanName),
        _row(cs, 'Billing interval', preview.newBillingInterval == 'yearly' ? 'Yearly' : 'Monthly'),
        Divider(height: 24, color: cs.outlineVariant),
        _row(cs, 'Remaining days (current period)', '${preview.remainingDaysInCurrentPeriod}'),
        _row(cs, 'Unused credit (current plan)', '\$${preview.unusedCreditFromCurrentPlanUSD.toStringAsFixed(2)}'),
        _row(cs, 'Existing credit balance', '\$${preview.existingCreditBalanceUSD.toStringAsFixed(2)}'),
        _row(cs, 'Total credit applied', '\$${preview.totalCreditAppliedUSD.toStringAsFixed(2)}'),
        if (preview.creditAppliedToBalanceUSD > 0)
          _row(cs, 'Credit added to balance', '\$${preview.creditAppliedToBalanceUSD.toStringAsFixed(2)}'),
        Divider(height: 24, color: cs.outlineVariant),
        _row(cs, 'Amount due today', '\$${preview.amountDueTodayUSD.toStringAsFixed(2)}', emphasize: true),
        const SizedBox(height: 16),
        LuxeButton(
          key: const Key('confirm_change'),
          label: 'Confirm change',
          height: 52,
          onPressed: () {
            Get.back();
            onConfirm();
          },
        ),
        const SizedBox(height: 8),
        LuxeButton(
          key: const Key('cancel_change'),
          label: 'Cancel',
          style: LuxeButtonStyle.ghost,
          height: 48,
          onPressed: () => Get.back(),
        ),
      ],
    );
  }

  Widget _row(ColorScheme cs, String label, String value, {bool emphasize = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Text(label, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant))),
        const SizedBox(width: 12),
        Text(value,
            style: TextStyle(
              fontSize: emphasize ? 18 : 14,
              fontWeight: emphasize ? FontWeight.w700 : FontWeight.w600,
              color: emphasize ? cs.primary : cs.onSurface,
            )),
      ]),
    );
  }
}
