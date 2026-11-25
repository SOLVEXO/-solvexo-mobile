import 'package:book_store_app/app/modules/category/models/product_model.dart';
import 'package:book_store_app/app/modules/home/widgets/horizontal_product_card.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/core/theme/base_spacing.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// A titled horizontal rail of products — reused for a seller storefront's
/// four merchandising sections (Pinned / New Arrivals / Best Sellers /
/// Trending). Strict no-fake-data: renders nothing at all when [products]
/// is empty, never an empty-state placeholder.
class ProductHorizontalSection extends StatelessWidget {
  final String title;
  final List<ProductModel> products;
  final bool showSold;

  const ProductHorizontalSection({
    super.key,
    required this.title,
    required this.products,
    this.showSold = false,
  });

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.only(bottom: BaseSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title.isNotEmpty) LuxeSectionHeader(title, padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 10)),
          SizedBox(
            // A horizontal list needs a bounded height, so it follows the text
            // scale; Nastaliq (Urdu) lines are taller than Latin ones.
            height: (145 + (Get.locale?.languageCode == 'ur' ? 44 : 0)) *
                MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
              itemCount: products.length,
              itemBuilder: (_, i) {
                final product = products[i];
                return Padding(
                  padding: const EdgeInsetsDirectional.only(end: 12),
                  child: SizedBox(
                    width: 280,
                    child: HorizontalProductCard(
                      prod: product,
                      showSold: showSold,
                      onTap: () => Get.toNamed(
                        Routes.productDetailsView,
                        arguments: {'productId': product.id},
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
