import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';

/// Selectable card used by the seller-type and what-you-sell steps.
/// A single column keeps the text readable at large text sizes.
class OnboardingOptionCard extends StatelessWidget {
  const OnboardingOptionCard({
    super.key,
    required this.emoji,
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
    this.multi = false,
  });

  final String emoji;
  final String title;
  final String description;
  final bool selected;
  final bool multi;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: '$title. $description',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: selected ? cs.primary : Colors.transparent, width: 1.5),
          ),
          child: LuxeSurface(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              ExcludeSemantics(child: Text(emoji, style: const TextStyle(fontSize: 28))),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: TextStyle(fontFamily: Luxe.serif, fontSize: 16, fontWeight: FontWeight.w600, color: cs.onSurface)),
                  const SizedBox(height: 2),
                  Text(description, style: TextStyle(fontSize: 12.5, height: 1.35, color: cs.onSurfaceVariant)),
                ]),
              ),
              const SizedBox(width: 10),
              Icon(
                selected
                    ? (multi ? Icons.check_box_rounded : Icons.radio_button_checked_rounded)
                    : (multi ? Icons.check_box_outline_blank_rounded : Icons.radio_button_unchecked_rounded),
                color: selected ? cs.primary : cs.outline,
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Serif heading + hint at the top of each step.
class OnboardingStepHeader extends StatelessWidget {
  const OnboardingStepHeader({super.key, required this.title, required this.hint});
  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: TextStyle(fontFamily: Luxe.serif, fontSize: 26, fontWeight: FontWeight.w600, color: cs.onSurface)),
      const SizedBox(height: 6),
      Text(hint, style: TextStyle(fontSize: 14, height: 1.4, color: cs.onSurfaceVariant)),
      const SizedBox(height: 18),
    ]);
  }
}
