import 'package:book_store_app/app/components/svg_icon.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:flutter/material.dart';

/// Quick-action tile. [highlighted] = the gold primary action.
class CustomActionCard extends StatelessWidget {
  const CustomActionCard({
    super.key,
    required this.icon,
    required this.label,
    this.subtitle,
    this.highlighted = false,
    this.onTap,
  });
  final String icon;
  final String label;
  final String? subtitle;
  final bool highlighted;
  final Function()? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fg = highlighted ? Luxe.onGold : cs.onSurface;
    final subFg = highlighted ? Luxe.onGold.withValues(alpha: .75) : cs.onSurfaceVariant;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: highlighted ? const EdgeInsets.all(14) : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            gradient: highlighted ? Luxe.goldGradient : null,
            color: highlighted ? null : cs.surface,
            borderRadius: BorderRadius.circular(22),
            border: highlighted ? null : Border.all(color: cs.outlineVariant.withValues(alpha: .7)),
            boxShadow: highlighted ? Luxe.shadowGold : null,
          ),
          child: highlighted
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      _iconTile(Luxe.onGold.withValues(alpha: .12), Luxe.onGold, 48),
                      Icon(Icons.arrow_outward_rounded, color: fg, size: 20),
                    ]),
                    const Spacer(),
                    Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w700)),
                    if (subtitle != null) Text(subtitle!, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: subFg, fontSize: 12)),
                  ],
                )
              : Row(children: [
                  _iconTile(Luxe.gold.withValues(alpha: .16), Luxe.goldDeep, 38),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: fg, fontSize: 14, fontWeight: FontWeight.w700)),
                      if (subtitle != null) Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: subFg, fontSize: 11)),
                    ]),
                  ),
                ]),
        ),
      ),
    );
  }

  Widget _iconTile(Color bg, Color fg, double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(size * .32)),
        alignment: Alignment.center,
        child: SvgIcon(assetName: icon, size: size * .5, color: fg),
      );
}
