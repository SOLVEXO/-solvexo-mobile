import 'package:book_store_app/app/modules/seller_finance/controllers/seller_finance_controller.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/utils/money.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FinanceStatsRow extends StatelessWidget {
  final SellerFinanceController controller;
  const FinanceStatsRow({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final growth = controller.revenueChange;
      final currency = controller.selectedCurrency.value;
      final cells = <Widget>[
        SellerStatCard(
          label: 'This Month',
          valueText: _compact(controller.monthRevenue, currency),
          // No "+0%" on a month with no revenue: that is not a comparison.
          delta: growth == 0 && controller.monthRevenue == 0 ? null : '${growth >= 0 ? '+' : ''}${growth.toInt()}%',
          deltaUp: growth == 0 && controller.monthRevenue == 0 ? null : growth >= 0,
          icon: Icons.trending_up_rounded,
        ),
        SellerStatCard(label: 'Platform Fees', valueText: _compact(controller.platformFees, currency), delta: 'This month', icon: Icons.percent_rounded),
        SellerStatCard(label: 'Total Paid Out', valueText: _compact(controller.totalPaidOut, currency), delta: 'All time', icon: Icons.account_balance_wallet_outlined),
        SellerStatCard(label: 'Pending Tax', valueText: _compact(controller.pendingTax, currency), delta: 'Est.', icon: Icons.receipt_long_outlined),
      ];
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            for (var i = 0; i < cells.length; i += 2)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Expanded(child: cells[i]),
                    const SizedBox(width: 10),
                    Expanded(child: cells[i + 1]),
                  ]),
                ),
              ),
          ],
        ),
      );
    });
  }

  /// The server's number, formatted (no rounding to K on the device).
  String _compact(double v, String currency) => Money.format(v, currency);
}
