import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/components/custom_refresh_wrapper.dart';
import 'package:book_store_app/app/modules/ai_studio/ai_format.dart';
import 'package:book_store_app/app/modules/ai_studio/ai_tool_meta.dart';
import 'package:book_store_app/app/modules/ai_studio/controllers/ai_generation_detail_controller.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/ai_luxe_widgets.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/generation_output_view.dart';
import 'package:book_store_app/app/modules/seller/widgets/screen_states.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AiGenerationDetailView extends GetView<AiGenerationDetailController> {
  const AiGenerationDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: const CustomAppBarTwo(title: 'Generation'),
      body: Obx(() {
        if (controller.isLoading.value) return const ListSkeleton(rows: 3, rowHeight: 120);
        final generation = controller.generation.value;
        if (generation == null) {
          return ErrorRetry(message: 'Could not load this generation.', onRetry: controller.reload);
        }
        final meta = AiToolMeta.byToolType(generation.toolType);
        final canApplyToProduct = generation.toolType == 'listing_writer' || generation.toolType == 'seo_booster';
        final rows = <(String, String)>[
          ...AiFormat.inputRows(generation),
          if (generation.isSucceeded && generation.creditsCharged > 0) ('Cost', AiFormat.credits(generation.creditsCharged)),
          if (generation.createdAt != null) ('Created', AiFormat.when(generation.createdAt)),
        ];

        return CustomRefreshWrapper(
          onRefresh: controller.reload,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
            children: [
              Row(
                children: [
                  AiToolIcon(meta.icon, size: 48),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(meta.title, style: TextStyle(fontFamily: Luxe.serif, fontSize: 22, fontWeight: FontWeight.w600, color: cs.onSurface)),
                  ),
                  AiStatusBadge(generation.status),
                ],
              ),
              if (rows.isNotEmpty) ...[
                const SizedBox(height: 16),
                LuxeSurface(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                  child: Column(
                    children: [
                      for (var i = 0; i < rows.length; i++) ...[
                        if (i > 0) Divider(height: 1, color: cs.outlineVariant),
                        _DetailRow(label: rows[i].$1, value: rows[i].$2),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (generation.isFailed)
                SellerNoteCard(
                  title: 'This generation failed',
                  text: generation.errorMessage ?? 'This generation failed. Credits were not charged.',
                  icon: Icons.error_outline_rounded,
                  tone: LuxeTone.bad,
                )
              else if (generation.isProcessing) ...[
                const AiGeneratingCard(label: 'Still running…'),
                const SizedBox(height: 12),
                LuxeButton(label: 'Check again', icon: Icons.refresh_rounded, style: LuxeButtonStyle.ghost, height: 48, onPressed: controller.reload),
              ] else if (generation.output != null)
                GenerationOutputView(toolType: generation.toolType, output: generation.output!),
              if (generation.isSucceeded && !generation.accepted) ...[
                const SizedBox(height: 8),
                LuxeButton(
                  key: const Key('aiUse'),
                  label: 'Use This',
                  loading: controller.isAccepting.value,
                  onPressed: () => controller.accept(),
                ),
                if (canApplyToProduct && generation.productId != null) ...[
                  const SizedBox(height: 10),
                  LuxeButton(
                    label: 'Use This & Apply to Product',
                    style: LuxeButtonStyle.ghost,
                    loading: controller.isAccepting.value,
                    onPressed: () => controller.accept(applyToProduct: true),
                  ),
                ],
              ] else if (generation.accepted) ...[
                const SizedBox(height: 8),
                AiAcceptedBadge(label: generation.appliedToProduct ? 'Accepted & applied to product' : 'Accepted'),
              ],
            ],
          ),
        );
      }),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 110, child: Text(label, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant))),
          Expanded(child: Text(value, textAlign: TextAlign.end, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: cs.onSurface))),
        ],
      ),
    );
  }
}
