import 'package:book_store_app/app/components/svg_icon.dart';
import 'package:book_store_app/config/resources/app_icons.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:flutter/material.dart';

/// Rounded-square icon button face (44 px) with an optional gold count badge.
class IconBadge extends StatelessWidget {
  final String icon;
  final int count;
  final Widget? child;
  final bool ischild;
  const IconBadge({
    super.key,
    this.ischild = false,
    this.icon = AppIcons.searchIcon,
    this.count = 0,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: cs.primary.withValues(alpha: .08),
            borderRadius: BorderRadius.circular(15),
          ),
          alignment: Alignment.center,
          child: ischild ? child : SvgIcon(assetName: icon, size: 20, color: cs.primary),
        ),
        if (count > 0)
          PositionedDirectional(
            top: -3,
            end: -3,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              decoration: BoxDecoration(
                gradient: Luxe.goldGradient,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: cs.surface, width: 1.5),
              ),
              alignment: Alignment.center,
              child: Text(
                count > 9 ? '9+' : count.toString(),
                style: const TextStyle(color: Luxe.onGold, fontSize: 10, fontWeight: FontWeight.w800, height: 1),
              ),
            ),
          ),
      ],
    );
  }
}
