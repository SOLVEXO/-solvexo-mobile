import 'package:book_store_app/app/modules/seller_onboarding/controllers/seller_onboarding_controller.dart';
import 'package:book_store_app/app/modules/seller_onboarding/widgets/onboarding_option_card.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Step4WhatYouSellGrid extends StatelessWidget {
  final SellerOnboardingController controller;

  const Step4WhatYouSellGrid({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const OnboardingStepHeader(
          title: 'What will you sell?',
          hint: "Select all that apply. We'll switch on the right tools for you.",
        ),
        Obx(() => Column(children: [
              for (final d in kWhatYouSell) ...[
                OnboardingOptionCard(
                  key: Key('sell_${d.name}'),
                  emoji: d.emoji,
                  title: d.name,
                  description: d.description,
                  multi: true,
                  selected: controller.whatYouSell.contains(d.option),
                  onTap: () => controller.toggleWhatYouSell(d.option),
                ),
                const SizedBox(height: 10),
              ],
            ])),
        Obx(() {
          final tools = controller.activatedTools;
          if (tools.isEmpty) return const SizedBox.shrink();
          return LuxeSurface(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text("Tools we'll switch on", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: cs.onSurface)),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final t in tools)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(99)),
                    child: Text(t.name, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: cs.onSurface)),
                  ),
              ]),
            ]),
          );
        }),
      ]),
    );
  }
}
