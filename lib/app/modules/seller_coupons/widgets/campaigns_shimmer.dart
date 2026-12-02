import 'package:book_store_app/app/modules/seller/widgets/screen_states.dart';
import 'package:flutter/material.dart';

class CampaignsShimmer extends StatelessWidget {
  const CampaignsShimmer({super.key});

  @override
  Widget build(BuildContext context) => const ListSkeleton(rows: 3, rowHeight: 200);
}
