import 'package:book_store_app/app/modules/seller/widgets/screen_states.dart';
import 'package:flutter/material.dart';

class FinanceShimmer extends StatelessWidget {
  const FinanceShimmer({super.key});

  @override
  Widget build(BuildContext context) => const ListSkeleton(rows: 5, rowHeight: 110);
}
