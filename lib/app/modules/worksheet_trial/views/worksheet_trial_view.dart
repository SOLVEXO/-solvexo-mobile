import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/generation_output_view.dart';
import 'package:book_store_app/app/modules/login/controller/auth_tabs_controller.dart';
import 'package:book_store_app/app/modules/worksheet_trial/controllers/worksheet_trial_controller.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class WorksheetTrialView extends GetView<WorksheetTrialController> {
  const WorksheetTrialView({super.key});

  void _goToSignup() {
    Get.toNamed(Routes.authTabView);
    // Best-effort: land directly on the "Sign up" tab (index 1) rather than
    // the default "Log in" tab — `AuthTabsController` is lazy-bound by
    // `LoginBinding` as part of pushing `Routes.authTabView`.
    if (Get.isRegistered<AuthTabsController>()) {
      Get.find<AuthTabsController>().switchTab(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: CustomAppBarTwo(title: 'Free Worksheet Builder'.tr),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 40),
        children: [
          // Pattern: Premium/Account hero card + LuxeField form + gold CTA.
          LuxeRise(
            child: LuxeHeroCard(
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(gradient: Luxe.goldGradient, borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.auto_awesome_rounded, color: Luxe.onGold, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text('Free trial — no sign-up needed. Generate a sample worksheet in seconds.'.tr, style: const TextStyle(fontSize: 14, height: 1.4, color: Colors.white)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          LuxeField(label: 'Subject'.tr, controller: controller.subjectCtrl, textInputAction: TextInputAction.next),
          const SizedBox(height: 12),
          LuxeField(label: 'Grade Level'.tr, controller: controller.gradeLevelCtrl, textInputAction: TextInputAction.next),
          const SizedBox(height: 12),
          LuxeField(label: '${'Topics (comma separated, up to'.tr} ${WorksheetTrialController.maxTopics})', controller: controller.topicsCtrl, maxLines: 2, keyboardType: TextInputType.multiline),
          const SizedBox(height: 18),
          LuxeSurface(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: Text('Number of questions'.tr, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: cs.onSurface))),
                    Obx(() => _StepperButton(icon: Icons.remove, label: 'Fewer'.tr, onTap: controller.decrementQuestions)),
                    SizedBox(
                      width: 52,
                      child: Center(
                        child: Obx(() => Text('${controller.questionCount.value}', style: TextStyle(fontFamily: Luxe.serif, fontSize: 22, fontWeight: FontWeight.w600, color: cs.onSurface))),
                      ),
                    ),
                    _StepperButton(icon: Icons.add, label: 'More'.tr, onTap: controller.incrementQuestions),
                  ],
                ),
                Divider(height: 22, color: cs.outlineVariant),
                Obx(
                  () => Row(
                    children: [
                      Expanded(child: Text('Include answer key'.tr, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: cs.onSurface))),
                      Switch(value: controller.includeAnswerKey.value, onChanged: (v) => controller.includeAnswerKey.value = v, activeColor: Luxe.onGold, activeTrackColor: Luxe.gold),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Obx(() => LuxeButton(
                key: const Key('trialGenerate'),
                label: (controller.isGenerating.value ? 'Generating...' : 'Generate with AI').tr,
                icon: Icons.auto_awesome_rounded,
                onPressed: controller.isGenerating.value ? null : controller.generate,
              )),
          const SizedBox(height: 22),
          Obx(() {
            final output = controller.result.value;
            if (output == null) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Result'.tr, style: TextStyle(fontFamily: Luxe.serif, fontSize: 17, fontWeight: FontWeight.w600, color: cs.onSurface)),
                const SizedBox(height: 10),
                LuxeSurface(
                  padding: const EdgeInsets.all(12),
                  child: GenerationOutputView(toolType: 'worksheet_builder', output: output),
                ),
                const SizedBox(height: 16),
                LuxeSurface(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Like what you see?'.tr, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: cs.onSurface)),
                      const SizedBox(height: 4),
                      Text('Sellers get unlimited generations, regenerate, and 5 more AI tools in AI Studio.'.tr, style: TextStyle(fontSize: 12, height: 1.4, color: cs.onSurfaceVariant)),
                      const SizedBox(height: 14),
                      LuxeButton(label: 'Create a free seller account to unlock AI Studio'.tr, onPressed: _goToSignup),
                    ],
                  ),
                ),
              ],
            );
          }),
        ],
      ),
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
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: cs.surface, shape: BoxShape.circle, border: Border.all(color: cs.outlineVariant)),
          child: Icon(icon, size: 20, color: cs.onSurface),
        ),
      ),
    );
  }
}
