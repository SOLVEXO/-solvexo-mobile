import 'package:book_store_app/app/modules/ai_studio/ai_format.dart';
import 'package:book_store_app/app/modules/ai_studio/ai_tool_meta.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/ai_luxe_widgets.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';

/// One tool tile on the AI Studio hub grid. [costCredits] is the server's
/// price for the tool; without it no badge is shown.
class AiToolGridCard extends StatelessWidget {
  final AiToolMeta meta;
  final int? costCredits;
  final VoidCallback onTap;

  const AiToolGridCard({super.key, required this.meta, this.costCredits, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: meta.title,
      child: GestureDetector(
        key: Key('tool_${meta.toolType}'),
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox.expand(
          child: LuxeSurface(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AiToolIcon(meta.icon),
                const SizedBox(height: 12),
                Text(meta.title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface)),
                const SizedBox(height: 4),
                Text(meta.description, style: TextStyle(fontSize: 12, height: 1.35, color: cs.onSurfaceVariant)),
                if (costCredits != null) ...[
                  const SizedBox(height: 10),
                  LuxeBadge(costCredits == 0 ? 'Free' : AiFormat.credits(costCredits!), icon: Icons.bolt_rounded),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
