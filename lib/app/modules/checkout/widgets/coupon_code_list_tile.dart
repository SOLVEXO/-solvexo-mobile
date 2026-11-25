import 'package:book_store_app/core/design/luxe.dart';
import 'package:flutter/material.dart';

class CouponCodeListTile extends StatelessWidget {
  final String title;
  final Function()? onTap;
  final Color? color;
  final String? subTitle;
  final bool isSubtitle;
  const CouponCodeListTile({
    super.key,
    this.isSubtitle = false,
    required this.title,
    this.onTap,
    this.color,
    this.subTitle,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: title,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: isSubtitle ? Luxe.gold.withValues(alpha: .12) : cs.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: isSubtitle ? Luxe.gold : cs.outlineVariant),
          ),
          child: Row(
            children: [
              Icon(Icons.local_offer_outlined, color: isSubtitle ? Luxe.goldDeep : cs.onSurfaceVariant, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: isSubtitle ? Luxe.goldDeep : cs.onSurface)),
                    if (isSubtitle && (subTitle ?? '').isNotEmpty) Text(subTitle!, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
