import 'package:book_store_app/core/design/luxe.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Serif section title with an optional "See all" action (44 px target).
class HomeSectionHeader extends StatelessWidget {
  final String title;
  final bool viewMore;
  final VoidCallback? onViewMore;

  const HomeSectionHeader({
    super.key,
    required this.title,
    this.viewMore = false,
    this.onViewMore,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 10, 12, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontFamily: Luxe.serif, fontSize: 22, height: 1.2, fontWeight: FontWeight.w700, color: cs.onSurface),
            ),
          ),
          if (viewMore)
            Semantics(
              button: true,
              child: GestureDetector(
                onTap: onViewMore ?? () {},
                behavior: HitTestBehavior.opaque,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
                  padding: const EdgeInsetsDirectional.only(start: 8, end: 8),
                  alignment: Alignment.center,
                  child: Text('See All'.tr, style: const TextStyle(color: Luxe.goldDeep, fontSize: 13, fontWeight: FontWeight.w800)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
