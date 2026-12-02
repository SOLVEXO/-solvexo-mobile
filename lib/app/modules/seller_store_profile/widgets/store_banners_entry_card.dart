import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Entry row to the storefront hero carousel (`/seller/store-banners`).
class StoreBannersEntryCard extends StatelessWidget {
  const StoreBannersEntryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return LuxeSurface(
      child: SellerSectionRow(
        icon: Icons.view_carousel_outlined,
        title: 'Storefront banners',
        subtitle: 'Manage your hero carousel',
        onTap: () => Get.toNamed(Routes.sellerStoreBanners),
      ),
    );
  }
}
