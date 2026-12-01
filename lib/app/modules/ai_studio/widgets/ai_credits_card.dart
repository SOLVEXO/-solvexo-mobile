import 'package:book_store_app/app/data/models/ai_studio/ai_credits_overview_model.dart';
import 'package:book_store_app/config/app_config.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Where a usage meter sits: gold normally, amber from 80%, red at 100%.
enum AiUsageLevel { normal, high, full }

/// Share of the monthly allowance used (0..1), straight from the server's
/// `usedThisMonth` and `monthlyAllowance`. Null when the plan has no
/// allowance (nothing to measure against).
double? aiUsageRatio(AiCreditsOverviewModel c) {
  if (c.monthlyAllowance <= 0) return null;
  return (c.usedThisMonth / c.monthlyAllowance).clamp(0.0, 1.0);
}

AiUsageLevel aiUsageLevel(double ratio) {
  if (ratio >= 1) return AiUsageLevel.full;
  if (ratio >= 0.8) return AiUsageLevel.high;
  return AiUsageLevel.normal;
}

/// Balance summary shown at the top of the AI Studio hub. Every number is the
/// server's; the balance counts up on first paint, nothing else animates but
/// the meter fill.
class AiCreditsCard extends StatelessWidget {
  final AiCreditsOverviewModel credits;
  final VoidCallback onBuyCredits;

  const AiCreditsCard({super.key, required this.credits, required this.onBuyCredits});

  @override
  Widget build(BuildContext context) {
    final ratio = aiUsageRatio(credits);
    final level = ratio == null ? AiUsageLevel.normal : aiUsageLevel(ratio);
    final meter = switch (level) {
      AiUsageLevel.full => const Color(0xFFFF6B81),
      AiUsageLevel.high => const Color(0xFFF2A93B),
      AiUsageLevel.normal => Luxe.gold,
    };
    final reset = credits.lastResetAt;
    return LuxeHeroCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('AI CREDITS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.1, color: Luxe.goldLight)),
              ),
              if (level == AiUsageLevel.high) const _MeterPill('Running low', Color(0xFFF2C46B)),
              if (level == AiUsageLevel.full) const _MeterPill('All used', Color(0xFFFFA3B1)),
            ],
          ),
          const SizedBox(height: 8),
          LuxeCountUp(
            credits.balance,
            style: const TextStyle(fontFamily: Luxe.serif, fontSize: 44, height: 1.1, fontWeight: FontWeight.w600, color: Colors.white),
          ),
          const Text('credits left', style: TextStyle(fontSize: 12, color: Colors.white70)),
          if (ratio != null) ...[
            const SizedBox(height: 14),
            Semantics(
              label: '${credits.usedThisMonth} of ${credits.monthlyAllowance} credits used this month',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: Container(
                  key: const Key('aiUsageMeter'),
                  height: 8,
                  color: Colors.white.withValues(alpha: .2),
                  alignment: AlignmentDirectional.centerStart,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: ratio),
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, __) => FractionallySizedBox(
                      widthFactor: v,
                      heightFactor: 1,
                      child: DecoratedBox(key: const Key('aiUsageFill'), decoration: BoxDecoration(color: meter, borderRadius: BorderRadius.circular(99))),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              runSpacing: 2,
              children: [
                Text('${credits.usedThisMonth} of ${credits.monthlyAllowance} used this month', style: const TextStyle(fontSize: 12, color: Colors.white70)),
                if (reset != null) Text('Last reset ${DateFormat('d MMM').format(reset.toLocal())}', style: const TextStyle(fontSize: 12, color: Colors.white70)),
              ],
            ),
          ] else ...[
            const SizedBox(height: 10),
            const Text('No monthly allowance on your plan.', style: TextStyle(fontSize: 12, color: Colors.white70)),
          ],
          if (AppFeatures.digitalPurchases) ...[
            const SizedBox(height: 16),
            LuxeButton(key: const Key('aiBuyCredits'), label: 'Buy more credits', expand: false, height: 46, onPressed: onBuyCredits),
          ],
        ],
      ),
    );
  }
}

/// Status pill on the navy card (readable on dark).
class _MeterPill extends StatelessWidget {
  const _MeterPill(this.label, this.color);
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: color.withValues(alpha: .18), borderRadius: BorderRadius.circular(99), border: Border.all(color: color.withValues(alpha: .5))),
      child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: .3)),
    );
  }
}
