import 'package:book_store_app/app/components/buyer_states.dart';
import 'package:flutter/material.dart';

class StoresShimmer extends StatelessWidget {
  const StoresShimmer({super.key});

  @override
  Widget build(BuildContext context) => const BuyerSkeleton(rows: 6, rowHeight: 86);
}
