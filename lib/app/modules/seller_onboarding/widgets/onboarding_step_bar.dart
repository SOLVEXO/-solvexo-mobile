import 'package:book_store_app/app/modules/seller_onboarding/controllers/seller_onboarding_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// "Step 2 of 4" label + a thin progress bar (keeps its size at large text).
class OnboardingStepBar extends StatelessWidget {
  final SellerOnboardingController controller;

  const OnboardingStepBar({super.key, required this.controller});

  static const _labels = ['Store info', 'Seller type', 'What you sell', 'Go live'];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Obx(() {
      final i = controller.step.value.index;
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Step ${i + 1} of ${_labels.length} · ${_labels[i]}',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
          const SizedBox(height: 8),
          Row(children: [
            for (var k = 0; k < _labels.length; k++) ...[
              Expanded(
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(color: k <= i ? cs.primary : cs.outlineVariant, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              if (k < _labels.length - 1) const SizedBox(width: 6),
            ],
          ]),
        ]),
      );
    });
  }
}
