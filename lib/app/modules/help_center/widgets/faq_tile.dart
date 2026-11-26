import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/faq_model.dart';

/// One FAQ as an expandable Luxe card. The answer opens in place; "Open full
/// article" still reaches the detail screen ([onTap]).
class FaqTile extends StatelessWidget {
  final FaqModel faq;
  final VoidCallback onTap;

  const FaqTile({super.key, required this.faq, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: LuxeExpandCard(
        title: faq.question,
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(color: Luxe.gold.withValues(alpha: .16), borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.help_outline_rounded, size: 18, color: Luxe.goldDeep),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(faq.answer, style: TextStyle(fontSize: 14, height: 1.5, color: cs.onSurface)),
            const SizedBox(height: 4),
            GestureDetector(
              onTap: onTap,
              behavior: HitTestBehavior.opaque,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text('Open full article'.tr, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Luxe.goldDeep)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
