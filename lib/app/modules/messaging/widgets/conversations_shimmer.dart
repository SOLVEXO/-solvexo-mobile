import 'package:book_store_app/app/components/buyer_states.dart';
import 'package:flutter/material.dart';

class ConversationsShimmer extends StatelessWidget {
  const ConversationsShimmer({super.key});

  @override
  Widget build(BuildContext context) => const BuyerSkeleton(rows: 6, rowHeight: 76);
}
