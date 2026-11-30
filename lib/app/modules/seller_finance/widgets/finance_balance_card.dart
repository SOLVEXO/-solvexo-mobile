import 'package:book_store_app/app/modules/seller_finance/controllers/seller_finance_controller.dart';
import 'package:book_store_app/app/modules/seller_finance/widgets/finance_request_payout_sheet.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Wallet hero: the available balance for the selected currency (the
/// server's number, never converted or animated), pending, next payout and
/// method, and Request payout.
class FinanceBalanceCard extends StatelessWidget {
  final SellerFinanceController controller;
  const FinanceBalanceCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Obx(() => controller.availableCurrencies.length > 1 ? _CurrencySwitcher(controller: controller) : const SizedBox.shrink()),
        Obx(() => controller.isFlaggedForReview ? _FlaggedBalanceBanner(reason: controller.flaggedReason) : const SizedBox.shrink()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Obx(() => SellerHeroMoneyCard(
                label: 'Available balance',
                value: controller.availableBalance,
                format: (_) => controller.amountLabel(controller.availableBalance),
                animate: false,
                footer: [
                  ('Pending', controller.amountLabel(controller.pendingBalance)),
                  ('Next payout', controller.nextPayoutDate),
                  ('Method', controller.paymentMethod),
                ],
              )),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: LuxeButton(
            key: const Key('requestPayout'),
            label: 'Request Payout',
            icon: Icons.payments_rounded,
            height: 52,
            onPressed: () => FinanceRequestPayoutSheet.show(context, controller),
          ),
        ),
      ],
    );
  }
}

/// Lets a seller who earns in more than one currency switch which wallet the
/// whole Finance screen is showing. Amounts are never converted.
class _CurrencySwitcher extends StatelessWidget {
  final SellerFinanceController controller;
  const _CurrencySwitcher({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final selected = controller.selectedCurrency.value;
      final all = controller.availableCurrencies.toList();
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final c in all) LuxeChip(label: c, selected: selected == c, onTap: () => controller.selectCurrency(c))],
        ),
      );
    });
  }
}

/// Shown above the balance card when a refund/chargeback exceeded what the
/// seller still had on hand: the negative balance is real debt against
/// future earnings, so it is made visible.
class _FlaggedBalanceBanner extends StatelessWidget {
  final String? reason;
  const _FlaggedBalanceBanner({required this.reason});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: SellerNoteCard(
        tone: LuxeTone.bad,
        icon: Icons.error_outline_rounded,
        title: 'Account flagged for review',
        text: reason ?? 'A refund exceeded your available balance — this will be deducted from future earnings.',
      ),
    );
  }
}
