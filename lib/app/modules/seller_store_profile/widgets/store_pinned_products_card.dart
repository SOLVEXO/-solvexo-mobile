import 'package:book_store_app/app/modules/seller_store_profile/controllers/seller_store_profile_controller.dart';
import 'package:book_store_app/app/modules/seller_store_profile/widgets/store_pinned_products_sheet.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Entry row for the pinned-products sheet: how many products are pinned.
class StorePinnedProductsCard extends StatelessWidget {
  final SellerStoreProfileController c;
  const StorePinnedProductsCard({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final store = c.store.value;
      final count = store?.pinnedProductIds.length ?? 0;
      return LuxeSurface(
        child: SellerSectionRow(
          icon: Icons.push_pin_outlined,
          title: 'Pinned products',
          subtitle: '$count selected',
          onTap: store == null
              ? null
              : () => StorePinnedProductsSheet.show(context, c),
        ),
      );
    });
  }
}
