import 'package:book_store_app/app/modules/seller/widgets/seller_sheet.dart';
import 'package:book_store_app/app/modules/seller_finance/controllers/seller_finance_controller.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Edits `frequency`/`dayOfWeek`/`dayOfMonth`/`minimumAmount`/`isEnabled` on
/// the store's payout schedule (`PATCH .../payout-schedule`).
class FinanceScheduleSheet extends StatefulWidget {
  final SellerFinanceController controller;
  const FinanceScheduleSheet({super.key, required this.controller});

  static void show(BuildContext context, SellerFinanceController controller) {
    showSellerSheet<void>(FinanceScheduleSheet(controller: controller));
  }

  @override
  State<FinanceScheduleSheet> createState() => _FinanceScheduleSheetState();
}

class _FinanceScheduleSheetState extends State<FinanceScheduleSheet> {
  static const _frequencies = ['daily', 'weekly', 'biweekly', 'monthly', 'manual'];
  static const _weekDays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  late String _frequency;
  late int _dayOfWeek;
  late final TextEditingController _dayOfMonthCtrl;
  late final TextEditingController _minimumCtrl;
  late bool _isEnabled;

  @override
  void initState() {
    super.initState();
    final s = widget.controller.payoutSchedule.value;
    _frequency = s.frequency;
    _dayOfWeek = s.dayOfWeek;
    _dayOfMonthCtrl = TextEditingController(text: s.dayOfMonth.toString());
    _minimumCtrl = TextEditingController(text: s.minimumAmount.toStringAsFixed(2));
    _isEnabled = s.isEnabled;
  }

  @override
  void dispose() {
    _dayOfMonthCtrl.dispose();
    _minimumCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final minimum = double.tryParse(_minimumCtrl.text.trim());
    final dayOfMonth = int.tryParse(_dayOfMonthCtrl.text.trim());
    if (minimum == null || minimum < 1) {
      Get.snackbar(
        'Invalid amount',
        'Minimum payout amount must be at least 1.00 ${widget.controller.selectedCurrency.value}',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    final ok = await widget.controller.updatePayoutSchedule(
      frequency: _frequency,
      dayOfWeek: _frequency == 'weekly' ? _dayOfWeek : null,
      dayOfMonth: _frequency == 'monthly' ? (dayOfMonth ?? 1).clamp(1, 28) : null,
      minimumAmount: minimum,
      isEnabled: _isEnabled,
    );
    if (ok && mounted) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    const gap = SizedBox(height: 14);
    return SellerSheetFrame(
      title: 'Payout Schedule',
      subtitle: widget.controller.payoutSchedule.value.saved ? null : 'This is the default schedule. Save to keep your own settings.',
      children: [
        Text('Frequency', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurface)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final f in _frequencies) LuxeChip(label: f[0].toUpperCase() + f.substring(1), selected: _frequency == f, onTap: () => setState(() => _frequency = f))],
        ),
        if (_frequency == 'weekly') ...[
          gap,
          Text('Day of Week', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurface)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [for (var i = 0; i < 7; i++) LuxeChip(label: _weekDays[i], selected: _dayOfWeek == i, onTap: () => setState(() => _dayOfWeek = i))]),
        ],
        if (_frequency == 'monthly') ...[
          gap,
          LuxeField(label: 'Day of Month (1-28)', controller: _dayOfMonthCtrl, keyboardType: TextInputType.number),
        ],
        gap,
        LuxeField(
          label: 'Minimum Payout Amount (${widget.controller.selectedCurrency.value})',
          controller: _minimumCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        gap,
        SellerToggleTile(icon: Icons.autorenew_rounded, title: 'Automatic payouts enabled', value: _isEnabled, onChanged: () => setState(() => _isEnabled = !_isEnabled)),
        const SizedBox(height: 18),
        Obx(() => LuxeButton(
              label: 'Save Schedule',
              height: 52,
              loading: widget.controller.isSavingSchedule.value,
              onPressed: widget.controller.isSavingSchedule.value ? null : _submit,
            )),
      ],
    );
  }
}
