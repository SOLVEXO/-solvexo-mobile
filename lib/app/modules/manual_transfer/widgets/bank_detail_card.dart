import 'package:book_store_app/app/data/models/payment/manual_payment_model.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/utils/toast_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// "Here's where to send the money": every account field the admin has
/// configured, each row copyable with one tap (44 px target).
class BankDetailCard extends StatelessWidget {
  final ManualPaymentBankDetails details;
  final String? instructions;

  const BankDetailCard({super.key, required this.details, this.instructions});

  void _copy(String value) {
    Clipboard.setData(ClipboardData(text: value));
    ToastUtil.showToast('Copied to clipboard');
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fields = details.filledFields;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: .7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance_rounded, size: 20, color: Luxe.goldDeep),
              const SizedBox(width: 8),
              Text('Transfer to this account'.tr, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: cs.onSurface)),
            ],
          ),
          const SizedBox(height: 10),
          if (fields.isEmpty)
            Text('Bank details are being set up — please check back shortly.'.tr, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant))
          else
            ...fields.map(
              (entry) => Row(
                children: [
                  SizedBox(width: 104, child: Text(entry.key, style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant))),
                  Expanded(child: Text(entry.value, style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface))),
                  IconButton(
                    tooltip: 'Copy'.tr,
                    constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                    onPressed: () => _copy(entry.value),
                    icon: const Icon(Icons.copy_rounded, size: 18, color: Luxe.goldDeep),
                  ),
                ],
              ),
            ),
          if (instructions != null && instructions!.isNotEmpty) ...[
            Divider(color: cs.outlineVariant),
            Text(instructions!, style: TextStyle(fontSize: 12.5, height: 1.45, color: cs.onSurfaceVariant)),
          ],
        ],
      ),
    );
  }
}
