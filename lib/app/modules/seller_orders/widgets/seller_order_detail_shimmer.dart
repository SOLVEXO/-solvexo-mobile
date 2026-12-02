import 'package:book_store_app/app/modules/seller/widgets/screen_states.dart';
import 'package:flutter/material.dart';

class SellerOrderDetailShimmer extends StatelessWidget {
  const SellerOrderDetailShimmer({super.key});

  @override
  Widget build(BuildContext context) => const ListSkeleton(rows: 4, rowHeight: 120);
}
