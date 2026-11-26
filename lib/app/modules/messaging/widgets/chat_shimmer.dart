import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ChatShimmer extends StatelessWidget {
  const ChatShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget bubble(AlignmentDirectional align, double width) => Align(
          alignment: align,
          child: Container(margin: const EdgeInsets.symmetric(vertical: 6), width: width, height: 44, decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(20))),
        );
    return Shimmer.fromColors(
      key: const Key('buyerSkeleton'),
      baseColor: cs.outlineVariant.withValues(alpha: .6),
      highlightColor: Theme.of(context).scaffoldBackgroundColor,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          bubble(AlignmentDirectional.centerStart, 190),
          bubble(AlignmentDirectional.centerEnd, 140),
          bubble(AlignmentDirectional.centerStart, 220),
          bubble(AlignmentDirectional.centerStart, 130),
          bubble(AlignmentDirectional.centerEnd, 170),
          bubble(AlignmentDirectional.centerEnd, 100),
        ],
      ),
    );
  }
}
