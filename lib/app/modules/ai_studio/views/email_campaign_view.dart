import 'package:book_store_app/app/modules/ai_studio/ai_format.dart';
import 'package:book_store_app/app/modules/ai_studio/ai_tool_meta.dart';
import 'package:book_store_app/app/modules/ai_studio/controllers/email_campaign_controller.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/ai_form_widgets.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/ai_luxe_widgets.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/simple_picker_sheet.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EmailCampaignView extends GetView<EmailCampaignController> {
  const EmailCampaignView({super.key});

  @override
  Widget build(BuildContext context) {
    return AiToolPage(
      meta: AiToolMeta.emailCampaigns,
      state: controller,
      onGenerate: controller.generate,
      skeletonLabel: 'Drafting your email…',
      emptyText: 'Your subject, preview text and email body will appear here.',
      lockedTitle: 'Email Campaigns is not on your plan',
      form: [
        const AiFieldLabel('Campaign Goal'),
        Obx(() => ChoiceChipGroup<String>(
              options: EmailCampaignController.goals,
              selected: controller.campaignGoal.value,
              labelBuilder: AiFormat.sentence,
              onSelected: (g) => controller.campaignGoal.value = g,
            )),
        const SizedBox(height: 16),
        const AiFieldLabel('Tone'),
        Obx(() => ChoiceChipGroup<String>(
              options: EmailCampaignController.tones,
              selected: controller.tone.value,
              labelBuilder: (t) => t[0].toUpperCase() + t.substring(1),
              onSelected: (t) => controller.tone.value = t,
            )),
        const SizedBox(height: 16),
        AiFieldLabel('Featured products (optional, up to ${EmailCampaignController.maxProducts})'),
        Obx(() => Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in controller.selectedProducts)
                  LuxeChip(
                    label: (p['name'] ?? '').toString(),
                    selected: true,
                    icon: Icons.close_rounded,
                    onTap: () => controller.removeProduct(p),
                  ),
                LuxeChip(
                  key: const Key('aiAddProduct'),
                  label: 'Add product',
                  selected: false,
                  icon: Icons.add_rounded,
                  onTap: () async {
                    final picked = await SimplePickerSheet.show<Map<String, dynamic>>(
                      context,
                      title: 'Add a product',
                      items: controller.pickableProducts,
                      itemLabel: (p) => (p['name'] ?? '').toString(),
                    );
                    if (picked != null) controller.addProduct(picked);
                  },
                ),
              ],
            )),
      ],
      resultBuilder: () {
        final result = controller.result.value;
        if (result == null) return null;
        return AiResultSection(
          toolType: 'email_campaigns',
          output: result.output,
          creditsCharged: result.creditsCharged,
          isGenerating: controller.isGenerating.value,
          accepted: controller.accepted.value,
          isAccepting: controller.isAccepting.value,
          onRegenerate: controller.regenerate,
          onUse: controller.accept,
        );
      },
    );
  }
}
