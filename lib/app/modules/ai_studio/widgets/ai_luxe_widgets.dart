import 'package:book_store_app/app/components/common_image_view.dart';
import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/components/skeleton.dart';
import 'package:book_store_app/app/modules/ai_studio/ai_format.dart';
import 'package:book_store_app/app/modules/ai_studio/ai_tool_meta.dart';
import 'package:book_store_app/app/modules/ai_studio/controllers/ai_generate_handling_mixin.dart';
import 'package:book_store_app/app/modules/ai_studio/controllers/ai_studio_hub_controller.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/generation_output_view.dart';
import 'package:book_store_app/app/modules/seller/widgets/plan_locked_card.dart';
import 'package:book_store_app/config/app_config.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

// Shared Luxe building blocks for the AI Studio screens (English only).

/// The credit cost of a tool as the server reported it on the hub, or null
/// when the hub is not open behind this screen (then no badge is shown: the
/// cost is never guessed).
int? aiCostFor(String toolType) {
  if (!Get.isRegistered<AiStudioHubController>()) return null;
  final credits = Get.find<AiStudioHubController>().credits.value;
  if (credits == null || !credits.toolCosts.containsKey(toolType)) return null;
  return credits.toolCosts[toolType];
}

/// The tool's cost pill in the app bar: the server's price from the hub's
/// credits, nothing when the hub is not open behind this screen.
class AiToolCostBadge extends StatelessWidget {
  const AiToolCostBadge({super.key, required this.toolType});
  final String toolType;

  @override
  Widget build(BuildContext context) {
    // An Obx with nothing observable inside throws, so only watch the hub when it exists.
    if (!Get.isRegistered<AiStudioHubController>()) return const SizedBox.shrink();
    return Obx(() {
      final cost = aiCostFor(toolType);
      return cost == null ? const SizedBox.shrink() : AiCreditBadge(cost);
    });
  }
}

/// Gold tile with a tool's icon.
class AiToolIcon extends StatelessWidget {
  const AiToolIcon(this.icon, {super.key, this.size = 42});
  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Luxe.gold.withValues(alpha: .3), Luxe.gold.withValues(alpha: .08)],
        ),
        borderRadius: BorderRadius.circular(size / 3),
      ),
      child: Icon(icon, size: size / 2, color: Luxe.goldDeep),
    );
  }
}

/// "⚡ 5 credits" pill shown in a tool's app bar.
class AiCreditBadge extends StatelessWidget {
  const AiCreditBadge(this.cost, {super.key});
  final int cost;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 16),
      child: Center(child: LuxeBadge(AiFormat.credits(cost), icon: Icons.bolt_rounded)),
    );
  }
}

/// done / failed / running pill for a generation.
class AiStatusBadge extends StatelessWidget {
  const AiStatusBadge(this.status, {super.key});
  final String status;

  @override
  Widget build(BuildContext context) {
    final tone = switch (status) {
      'succeeded' => LuxeTone.ok,
      'failed' => LuxeTone.bad,
      _ => LuxeTone.warn,
    };
    return LuxeBadge(AiFormat.statusLabel(status), tone: tone, icon: status == 'processing' ? Icons.schedule_rounded : null);
  }
}

/// Small caps label above a block.
class AiEyebrow extends StatelessWidget {
  const AiEyebrow(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Text(
      text.toUpperCase(),
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.1, color: cs.onSurfaceVariant),
    );
  }
}

// ───────────────────────────── States ─────────────────────────────

/// Loading skeleton shown while a generation runs.
class AiGeneratingCard extends StatelessWidget {
  const AiGeneratingCard({super.key, this.label = 'Generating…'});
  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return LuxeSurface(
      key: const Key('aiSkeleton'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Skeleton(height: 14, width: 140, cornerRadius: 8),
          const SizedBox(height: 12),
          const Skeleton(height: 12, width: double.infinity, cornerRadius: 8),
          const SizedBox(height: 8),
          const Skeleton(height: 12, width: 260, cornerRadius: 8),
          const SizedBox(height: 8),
          const Skeleton(height: 12, width: 200, cornerRadius: 8),
          const SizedBox(height: 12),
          Text(label, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
        ],
      ),
    );
  }
}

/// Error card with Retry.
class AiErrorCard extends StatelessWidget {
  const AiErrorCard({super.key, required this.message, required this.onRetry, this.title = "Couldn't finish this"});
  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return SellerNoteCard(
      key: const Key('aiError'),
      title: title,
      text: message,
      icon: Icons.error_outline_rounded,
      tone: LuxeTone.bad,
      action: Align(
        alignment: AlignmentDirectional.centerStart,
        child: LuxeButton(
          key: const Key('aiRetry'),
          label: 'Retry',
          icon: Icons.refresh_rounded,
          style: LuxeButtonStyle.ghost,
          expand: false,
          height: 44,
          onPressed: onRetry,
        ),
      ),
    );
  }
}

/// Edudeen switched this AI feature off.
class AiOffCard extends StatelessWidget {
  const AiOffCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const SellerNoteCard(
      key: Key('aiOff'),
      title: 'AI is switched off',
      text: 'Edudeen has turned this AI feature off for now. Your credits were not charged. Please try again later.',
      icon: Icons.power_settings_new_rounded,
      tone: LuxeTone.warn,
    );
  }
}

/// Wording for "not enough credits". The server's own sentence tells sellers
/// to buy credits or upgrade, so while digital purchases are off the two
/// numbers it sent are used instead (no payment hint).
String aiInsufficientText({int? required, int? balance, String? message}) {
  final numbers = required != null && balance != null ? 'This generation costs $required credits and you have $balance.' : null;
  if (AppFeatures.digitalPurchases) return message ?? numbers ?? 'You need more AI credits to run this generation.';
  return numbers ?? 'You need more AI credits to run this generation.';
}

/// The wallet could not cover the generation. Both numbers are the server's.
class AiInsufficientCard extends StatelessWidget {
  const AiInsufficientCard({super.key, required this.info});
  final AiInsufficient info;

  @override
  Widget build(BuildContext context) {
    final text = aiInsufficientText(required: info.required, balance: info.balance, message: info.message);
    return SellerNoteCard(
      key: const Key('aiInsufficient'),
      title: 'Not enough AI credits',
      text: text,
      icon: Icons.bolt_rounded,
      tone: LuxeTone.warn,
    );
  }
}

/// The plan does not include this tool. With digital purchases off it shows
/// the plain sentence only: no Upgrade button and no payment hint.
class AiPlanLockedCard extends StatelessWidget {
  const AiPlanLockedCard({super.key, required this.title, this.message});
  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final purchases = AppFeatures.digitalPurchases;
    return SellerLockCard(
      key: const Key('aiLocked'),
      title: title,
      text: purchases && (message ?? '').isNotEmpty ? message! : PlanLockedCard.lockedPlainText,
      action: purchases
          ? LuxeButton(label: 'Upgrade plan', expand: false, height: 44, onPressed: PlanLockedCard.openPlans)
          : null,
    );
  }
}

/// Shown before the first result.
class AiEmptyResult extends StatelessWidget {
  const AiEmptyResult({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      key: const Key('aiEmpty'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: cs.outlineVariant, style: BorderStyle.solid),
      ),
      child: Column(
        children: [
          const AiToolIcon(Icons.auto_awesome_rounded, size: 48),
          const SizedBox(height: 12),
          Text(text, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, height: 1.4, color: cs.onSurfaceVariant)),
        ],
      ),
    );
  }
}

// ───────────────────────────── Result ─────────────────────────────

/// The result block of a tool: output cards, what it cost, Regenerate and Use.
class AiResultSection extends StatelessWidget {
  const AiResultSection({
    super.key,
    required this.toolType,
    required this.output,
    required this.isGenerating,
    required this.accepted,
    required this.isAccepting,
    required this.onRegenerate,
    required this.onUse,
    this.creditsCharged = 0,
    this.note,
  });

  final String toolType;
  final Map<String, dynamic> output;
  final bool isGenerating;
  final bool accepted;
  final bool isAccepting;
  final VoidCallback onRegenerate;
  final VoidCallback onUse;
  final int creditsCharged;
  final Widget? note;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Result', style: TextStyle(fontFamily: Luxe.serif, fontSize: 17, fontWeight: FontWeight.w600, color: cs.onSurface)),
            ),
            if (creditsCharged > 0) LuxeBadge('Used ${AiFormat.credits(creditsCharged)}', icon: Icons.bolt_rounded),
          ],
        ),
        const SizedBox(height: 10),
        GenerationOutputView(toolType: toolType, output: output),
        if (note != null) ...[const SizedBox(height: 4), note!],
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: LuxeButton(
                key: const Key('aiRegenerate'),
                label: 'Regenerate',
                icon: Icons.refresh_rounded,
                style: LuxeButtonStyle.ghost,
                height: 48,
                loading: isGenerating,
                onPressed: onRegenerate,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: accepted
                  ? const AiAcceptedBadge()
                  : LuxeButton(
                      key: const Key('aiUse'),
                      label: 'Use This',
                      height: 48,
                      loading: isAccepting,
                      onPressed: onUse,
                    ),
            ),
          ],
        ),
      ],
    );
  }
}

/// "Accepted" pill shown in place of the Use button.
class AiAcceptedBadge extends StatelessWidget {
  const AiAcceptedBadge({super.key, this.label = 'Accepted'});
  final String label;

  @override
  Widget build(BuildContext context) {
    const ok = Color(0xFF17A07A);
    return Container(
      key: const Key('aiAccepted'),
      constraints: const BoxConstraints(minHeight: 48),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(color: ok.withValues(alpha: .13), borderRadius: BorderRadius.circular(18)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_rounded, color: ok, size: 18),
          const SizedBox(width: 6),
          Flexible(child: Text(label, textAlign: TextAlign.center, style: const TextStyle(color: ok, fontWeight: FontWeight.w600, fontSize: 14))),
        ],
      ),
    );
  }
}

/// Before / After photos of an enhancement.
class AiBeforeAfter extends StatelessWidget {
  const AiBeforeAfter({super.key, required this.beforeUrl, required this.afterUrl});
  final String? beforeUrl;
  final String? afterUrl;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _Shot(label: 'Before', url: beforeUrl)),
        const SizedBox(width: 12),
        Expanded(child: _Shot(label: 'After', url: afterUrl)),
      ],
    );
  }
}

class _Shot extends StatelessWidget {
  const _Shot({required this.label, required this.url});
  final String label;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: AspectRatio(
            aspectRatio: 1,
            child: url != null && url!.isNotEmpty
                ? CommonImageView(url: url, fit: BoxFit.cover)
                : Container(color: cs.surfaceContainerHighest, child: Icon(Icons.image_outlined, color: cs.onSurfaceVariant)),
          ),
        ),
      ],
    );
  }
}

// ───────────────────────────── Tool page ─────────────────────────────

/// Page frame shared by the five generate screens: header (with the tool's
/// credit cost), the form, a Generate button and every state below it:
/// loading skeleton, error + Retry, not enough credits, AI switched off,
/// plan-locked and the empty first state.
class AiToolPage extends StatelessWidget {
  const AiToolPage({
    super.key,
    required this.meta,
    required this.state,
    required this.form,
    required this.onGenerate,
    required this.resultBuilder,
    required this.skeletonLabel,
    required this.emptyText,
    this.generateEnabled,
    this.afterForm,
    this.lockedTitle,
  });

  final AiToolMeta meta;
  final AiGenerateHandlingMixin state;
  final List<Widget> form;
  final VoidCallback onGenerate;

  /// Builds the result block, or returns null when there is no result yet.
  final Widget? Function() resultBuilder;
  final String skeletonLabel;
  final String emptyText;
  final bool Function()? generateEnabled;

  /// Extra block between the Generate button and the states (e.g. the price
  /// advisory note).
  final Widget? afterForm;
  final String? lockedTitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarTwo(
        title: meta.title,
        actions: [AiToolCostBadge(toolType: meta.toolType)],
      ),
      body: Obx(() {
        final locked = state.planLockedMessage.value;
        if (locked != null) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
            children: [AiPlanLockedCard(title: lockedTitle ?? "${meta.title} isn't on your plan", message: locked)],
          );
        }
        final generating = state.isGenerating.value;
        final error = state.generateError.value;
        final insufficient = state.insufficient.value;
        final off = state.aiOff.value;
        final enabled = generateEnabled?.call() ?? true;
        final result = generating ? null : resultBuilder();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
          children: [
            if (off) ...[const AiOffCard(), const SizedBox(height: 16)],
            ...form,
            const SizedBox(height: 22),
            LuxeButton(
              key: const Key('aiGenerate'),
              label: 'Generate with AI',
              icon: Icons.auto_awesome_rounded,
              loading: generating,
              onPressed: enabled && !generating ? onGenerate : null,
            ),
            if (afterForm != null) ...[const SizedBox(height: 14), afterForm!],
            const SizedBox(height: 18),
            if (generating)
              AiGeneratingCard(label: skeletonLabel)
            else ...[
              if (error != null) ...[AiErrorCard(message: error, onRetry: onGenerate), const SizedBox(height: 16)],
              if (insufficient != null) ...[AiInsufficientCard(info: insufficient), const SizedBox(height: 16)],
              if (result != null)
                result
              else if (error == null && insufficient == null)
                AiEmptyResult(text: emptyText),
            ],
          ],
        );
      }),
    );
  }
}
