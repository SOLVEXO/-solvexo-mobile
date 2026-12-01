import 'package:book_store_app/app/data/repositories/platform_plans_repository.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/ai_luxe_widgets.dart';
import 'package:book_store_app/app/modules/seller/widgets/seller_sheet.dart';
import 'package:book_store_app/config/app_config.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Shown whenever a generate call comes back `402 INSUFFICIENT_AI_CREDITS`.
/// Reuses the existing platform add-on purchase flow (`extra_ai_credits`,
/// 500 credits/unit) — no separate AI Studio payment path. With digital
/// purchases off it only tells the seller what happened.
class InsufficientCreditsSheet extends StatefulWidget {
  final String storeId;
  final int? required;
  final int? balance;
  final String? message;

  const InsufficientCreditsSheet({
    super.key,
    required this.storeId,
    this.required,
    this.balance,
    this.message,
  });

  /// Returns true if the seller successfully bought more credits.
  static Future<bool> show({
    required String storeId,
    int? required,
    int? balance,
    String? message,
  }) async {
    final result = await showSellerSheet<bool>(
      InsufficientCreditsSheet(storeId: storeId, required: required, balance: balance, message: message),
    );
    return result ?? false;
  }

  @override
  State<InsufficientCreditsSheet> createState() => _InsufficientCreditsSheetState();
}

class _InsufficientCreditsSheetState extends State<InsufficientCreditsSheet> {
  final _repo = PlatformPlansRepository();
  bool _purchasing = false;

  Future<void> _buy() async {
    if (!AppFeatures.digitalPurchases || _purchasing) return;
    setState(() => _purchasing = true);
    final ok = await _repo.purchaseAddon(widget.storeId, addonType: 'extra_ai_credits');
    if (!mounted) return;
    setState(() => _purchasing = false);
    if (ok) Get.back(result: true);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = aiInsufficientText(required: widget.required, balance: widget.balance, message: widget.message);
    return SellerSheetFrame(
      title: 'Not enough AI credits',
      children: [
        const Center(child: AiToolIcon(Icons.bolt_rounded, size: 56)),
        const SizedBox(height: 14),
        Text(text, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, height: 1.45, color: cs.onSurfaceVariant)),
        const SizedBox(height: 20),
        if (AppFeatures.digitalPurchases) ...[
          LuxeButton(label: 'Buy 500 credits', loading: _purchasing, onPressed: _buy),
          const SizedBox(height: 10),
          LuxeButton(label: 'Cancel', style: LuxeButtonStyle.ghost, onPressed: () => Get.back(result: false)),
        ] else
          LuxeButton(label: 'OK', onPressed: () => Get.back(result: false)),
      ],
    );
  }
}
