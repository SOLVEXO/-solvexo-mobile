import 'package:book_store_app/app/data/repositories/platform_plans_repository.dart';
import 'package:book_store_app/app/modules/seller_platform_plans/widgets/plan_change_preview_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final scale in [1.0, 1.3]) {
    testWidgets('plan change sheet shows the server figures and fits (scale $scale)', (t) async {
      await t.pumpWidget(MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(size: const Size(390, 844), textScaler: TextScaler.linear(scale), padding: const EdgeInsets.only(top: 47)),
          child: Scaffold(
            body: PlanChangePreviewSheet(
              onConfirm: () {},
              preview: const PlatformPlanPreviewResult(
                direction: 'upgrade',
                currentPlanName: 'Free',
                currentAmountUSD: 0,
                newPlanName: 'Pro',
                newAmountUSD: 29,
                newBillingInterval: 'monthly',
                remainingDaysInCurrentPeriod: 12,
                unusedCreditFromCurrentPlanUSD: 0,
                existingCreditBalanceUSD: 0,
                totalCreditAppliedUSD: 0,
                amountDueTodayUSD: 29,
                creditAppliedToBalanceUSD: 0,
                effectiveImmediately: true,
              ),
            ),
          ),
        ),
      ));
      expect(find.text('Upgrade'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      expect(find.text('\$29.00'), findsOneWidget);
      expect(find.byKey(const Key('confirm_change')), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
