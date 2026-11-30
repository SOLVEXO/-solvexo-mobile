import 'package:book_store_app/app/modules/seller_onboarding/controllers/seller_onboarding_controller.dart';
import 'package:book_store_app/app/modules/seller_onboarding/widgets/onboarding_option_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Step3SellerTypeGrid extends StatelessWidget {
  final SellerOnboardingController controller;

  const Step3SellerTypeGrid({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const OnboardingStepHeader(
          title: 'What kind of seller are you?',
          hint: "We'll personalise your dashboard and tools based on your answer.",
        ),
        Obx(() => Column(children: [
              for (final d in kSellerTypes) ...[
                OnboardingOptionCard(
                  key: Key('type_${d.name}'),
                  emoji: d.emoji,
                  title: d.name,
                  description: d.description,
                  selected: controller.sellerType.value == d.type,
                  onTap: () => controller.selectSellerType(d.type),
                ),
                const SizedBox(height: 10),
              ],
            ])),
      ]),
    );
  }
}
