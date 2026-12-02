import 'package:book_store_app/app/modules/ai_studio/ai_tool_meta.dart';
import 'package:book_store_app/app/modules/ai_studio/controllers/worksheet_builder_controller.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/ai_form_widgets.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/ai_luxe_widgets.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class WorksheetBuilderView extends GetView<WorksheetBuilderController> {
  const WorksheetBuilderView({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AiToolPage(
      meta: AiToolMeta.worksheetBuilder,
      state: controller,
      onGenerate: controller.generate,
      skeletonLabel: 'Building your worksheet…',
      emptyText: 'Your worksheet questions and answer key will appear here.',
      form: [
        const AiFieldLabel('Subject'),
        SellerInput(controller: controller.subjectCtrl, hintText: 'e.g. Fractions'),
        const SizedBox(height: 16),
        const AiFieldLabel('Grade Level'),
        SellerInput(controller: controller.gradeLevelCtrl, hintText: 'e.g. Grade 4'),
        const SizedBox(height: 16),
        const AiFieldLabel('Topics (comma separated)'),
        SellerInput(controller: controller.topicsCtrl, hintText: 'e.g. adding fractions, simplifying', maxLines: 2),
        const SizedBox(height: 16),
        LuxeSurface(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(child: Text('Number of questions', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: cs.onSurface))),
                  _StepperButton(icon: Icons.remove, label: 'Fewer questions', onTap: controller.decrementQuestions),
                  SizedBox(
                    width: 52,
                    child: Center(
                      child: Obx(() => Text('${controller.questionCount.value}', style: TextStyle(fontFamily: Luxe.serif, fontSize: 22, fontWeight: FontWeight.w600, color: cs.onSurface))),
                    ),
                  ),
                  _StepperButton(icon: Icons.add, label: 'More questions', onTap: controller.incrementQuestions),
                ],
              ),
              Divider(height: 22, color: cs.outlineVariant),
              Obx(
                () => Row(
                  children: [
                    Expanded(child: Text('Include answer key', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: cs.onSurface))),
                    Switch(
                      value: controller.includeAnswerKey.value,
                      onChanged: (v) => controller.includeAnswerKey.value = v,
                      activeColor: Luxe.onGold,
                      activeTrackColor: Luxe.gold,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
      resultBuilder: () {
        final result = controller.result.value;
        if (result == null) return null;
        return AiResultSection(
          toolType: 'worksheet_builder',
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

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _StepperButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(14)),
          child: Icon(icon, size: 20, color: cs.onSurface),
        ),
      ),
    );
  }
}
