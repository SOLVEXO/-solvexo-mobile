import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/components/custom_refresh_wrapper.dart';
import 'package:book_store_app/app/components/skeleton.dart';
import 'package:book_store_app/app/modules/ai_studio/ai_tool_meta.dart';
import 'package:book_store_app/app/modules/ai_studio/controllers/ai_studio_hub_controller.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/ai_credits_card.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/ai_luxe_widgets.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/ai_tool_grid_card.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AiStudioHubView extends GetView<AiStudioHubController> {
  const AiStudioHubView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarTwo(
        title: 'AI Studio',
        actions: [_HistoryButton(onTap: controller.openHistory)],
      ),
      body: Obx(() {
        if (controller.isLoading.value) return const _HubSkeleton();

        final credits = controller.credits.value;
        final tools = AiToolMeta.all;
        return CustomRefreshWrapper(
          onRefresh: controller.refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
            children: [
              if (credits != null)
                AiCreditsCard(credits: credits, onBuyCredits: controller.buyCredits)
              else
                AiErrorCard(title: 'Credits unavailable', message: 'Could not load your AI credits.', onRetry: controller.refresh),
              const SizedBox(height: 24),
              const AiEyebrow('Tools'),
              const SizedBox(height: 10),
              for (var i = 0; i < tools.length; i += 2) ...[
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var j = i; j < i + 2; j++) ...[
                        if (j > i) const SizedBox(width: 12),
                        Expanded(
                          child: j < tools.length
                              ? AiToolGridCard(
                                  meta: tools[j],
                                  costCredits: credits != null && credits.toolCosts.containsKey(tools[j].toolType) ? credits.toolCosts[tools[j].toolType] : null,
                                  onTap: () => controller.openTool(tools[j].route),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 4),
              const SellerNoteCard(
                text: 'Some tools depend on your plan, and Edudeen can switch AI off at any time.',
                icon: Icons.lock_outline_rounded,
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _HistoryButton extends StatelessWidget {
  const _HistoryButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 16),
      child: Center(
        child: Semantics(
          button: true,
          label: 'History',
          excludeSemantics: true,
          child: GestureDetector(
            key: const Key('aiHistoryButton'),
            onTap: onTap,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: cs.outlineVariant),
              ),
              child: Icon(Icons.history_rounded, size: 21, color: cs.onSurface),
            ),
          ),
        ),
      ),
    );
  }
}

class _HubSkeleton extends StatelessWidget {
  const _HubSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const Key('aiHubSkeleton'),
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
      children: [
        const Skeleton(height: 170, width: double.infinity, cornerRadius: 26),
        const SizedBox(height: 24),
        for (var i = 0; i < 3; i++) ...[
          const Row(
            children: [
              Expanded(child: Skeleton(height: 150, width: double.infinity, cornerRadius: 22)),
              SizedBox(width: 12),
              Expanded(child: Skeleton(height: 150, width: double.infinity, cornerRadius: 22)),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
