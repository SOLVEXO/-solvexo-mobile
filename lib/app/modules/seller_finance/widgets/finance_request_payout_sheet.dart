import 'package:book_store_app/app/data/models/finance/payout_method_model.dart';
import 'package:book_store_app/app/modules/seller/widgets/seller_sheet.dart';
import 'package:book_store_app/app/modules/seller_finance/controllers/seller_finance_controller.dart';
import 'package:book_store_app/app/modules/seller_finance/widgets/finance_payout_methods_sheet.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/utils/money.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FinanceRequestPayoutSheet extends StatefulWidget {
  final SellerFinanceController controller;
  const FinanceRequestPayoutSheet({super.key, required this.controller});

  static void show(BuildContext context, SellerFinanceController controller) {
    showSellerSheet<void>(FinanceRequestPayoutSheet(controller: controller));
  }

  @override
  State<FinanceRequestPayoutSheet> createState() => _FinanceRequestPayoutSheetState();
}

class _FinanceRequestPayoutSheetState extends State<FinanceRequestPayoutSheet> {
  late final TextEditingController _amountCtrl;
  late final TextEditingController _notesCtrl;
  String? _selectedMethodId;

  /// The wallet the payout comes from (payouts debit the method's currency).
  late String _currency;

  @override
  void initState() {
    super.initState();
    _amountCtrl = TextEditingController();
    _notesCtrl = TextEditingController();
    final methods = widget.controller.payoutMethods;
    final active = methods.where((m) => m.isActive).toList();
    // Prefer a default method in the currently-selected wallet's currency so
    // the balance/amount shown on open matches the screen the seller came
    // from; fall back to any default, then any active method.
    final currency = widget.controller.selectedCurrency.value;
    _currency = currency;
    final currencyDefaults = active.where((m) => m.currency == currency && m.isDefault);
    final anyDefaults = active.where((m) => m.isDefault);
    _selectedMethodId = currencyDefaults.isNotEmpty
        ? currencyDefaults.first.id
        : (anyDefaults.isNotEmpty ? anyDefaults.first.id : (active.isNotEmpty ? active.first.id : null));
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amount = double.tryParse(_amountCtrl.text.trim());
    // API: "amount must not be less than 1" (in the wallet's currency).
    if (amount == null || amount < 1) {
      Get.snackbar('Invalid amount',
          'Enter an amount of at least ${Money.format(1, _currency)}',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (_selectedMethodId == null) {
      Get.snackbar('No payout method', 'Add a payout method first.', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    final ok = await widget.controller.requestPayout(
      amount: amount,
      payoutMethodId: _selectedMethodId!,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    );
    if (ok && mounted) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Obx(() {
      final methods = widget.controller.payoutMethods;
      final wallets = widget.controller.availableCurrencies;
      final currency = _currency.isNotEmpty ? _currency : (wallets.isNotEmpty ? wallets.first : '');
      final activeMethods = methods.where((m) => m.isActive && m.currency == currency).toList();
      if (!activeMethods.any((m) => m.id == _selectedMethodId)) {
        _selectedMethodId = activeMethods.isNotEmpty ? activeMethods.first.id : null;
      }
      final wallet = widget.controller.dashboard.value.walletFor(currency);
      return SellerSheetFrame(
        title: 'Request Payout',
        subtitle: 'Available balance: ${wallet.amountLabel(wallet.availableBalance)}',
        children: [
          if (wallets.length > 1) ...[
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final c in wallets) LuxeChip(key: Key('payoutWallet_$c'), label: '$c wallet', selected: c == currency, onTap: () => setState(() => _currency = c)),
            ]),
            const SizedBox(height: 14),
          ],
          if (activeMethods.isEmpty)
            _NoMethodsPrompt(controller: widget.controller)
          else ...[
            Text('Payout Method', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurface)),
            const SizedBox(height: 8),
            ...activeMethods.map((m) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _MethodRadioTile(method: m, selected: _selectedMethodId == m.id, onTap: () => setState(() => _selectedMethodId = m.id)),
                )),
            const SizedBox(height: 6),
            LuxeField(label: 'Amount ($currency)', controller: _amountCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
            const SizedBox(height: 12),
            LuxeField(label: 'Notes (optional)', controller: _notesCtrl, maxLines: 2),
            const SizedBox(height: 18),
            Obx(() => LuxeButton(
                  label: 'Request Payout',
                  height: 52,
                  loading: widget.controller.isRequestingPayout.value,
                  onPressed: widget.controller.isRequestingPayout.value ? null : _submit,
                )),
          ],
        ],
      );
    });
  }
}

class _MethodRadioTile extends StatelessWidget {
  final PayoutMethodModel method;
  final bool selected;
  final VoidCallback onTap;
  const _MethodRadioTile({required this.method, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return LuxeOptionCard(
      selected: selected,
      onTap: onTap,
      child: Row(children: [
        Expanded(child: Text('${method.displayLabel} · ${method.currency}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600))),
        if (method.isDefault) const LuxeBadge('Default', tone: LuxeTone.ok),
      ]),
    );
  }
}

class _NoMethodsPrompt extends StatelessWidget {
  final SellerFinanceController controller;
  const _NoMethodsPrompt({required this.controller});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('You need an active payout method before requesting a payout.', style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant)),
        const SizedBox(height: 14),
        LuxeButton(
          label: 'Add Payout Method',
          height: 52,
          onPressed: () {
            Get.back();
            FinancePayoutMethodFormSheet.show(context, controller);
          },
        ),
      ],
    );
  }
}
