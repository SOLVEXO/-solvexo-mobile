import 'package:book_store_app/core/design/luxe.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Home > Category trail (Luxe): quiet captions, gold current page, RTL-safe.
class CustomBreadCrumbs extends StatelessWidget {
  final String categoryName;

  const CustomBreadCrumbs({super.key, required this.categoryName});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Get.back(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.home_rounded, size: 16, color: cs.onSurfaceVariant),
              const SizedBox(width: 6),
              Text('Home'.tr, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            ]),
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 4),
          child: Icon(Icons.chevron_right_rounded, size: 18, color: cs.onSurfaceVariant),
        ),
        Flexible(
          child: Text(categoryName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Luxe.goldDeep)),
        ),
      ],
    );
  }
}
