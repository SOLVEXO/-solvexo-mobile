import 'package:book_store_app/config/app_config.dart';
import 'package:book_store_app/app/components/wishlist_heart_button.dart';
import 'package:book_store_app/app/data/services/currency_controller.dart';
import 'package:book_store_app/app/modules/category/controllers/product_controller.dart';
import 'package:book_store_app/app/modules/category/models/product_model.dart';
import 'package:book_store_app/app/modules/home/controllers/home_controller.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProductCard extends StatelessWidget {
  final int index;
  final ProductModel product;

  ProductCard({super.key, required this.product, required this.index});

  final homeController = Get.find<HomeController>();

  ProductController get productController {
    if (!Get.isRegistered<ProductController>()) Get.put(ProductController());
    return Get.find<ProductController>();
  }

  CurrencyController get currencyController {
    if (!Get.isRegistered<CurrencyController>()) {
      Get.put(CurrencyController(), permanent: true);
    }
    return Get.find<CurrencyController>();
  }

  @override
  Widget build(BuildContext context) {
    final seller = product.sellerName?.isNotEmpty == true ? product.sellerName! : null;
    return Obx(() {
      // Prices are the server's numbers, formatted only (never computed).
      final formatted = currencyController.format(product.price, product.currency);
      final price = product.price == 0 && !product.hasPriceRange
          ? 'Free'.tr
          : product.hasPriceRange
          ? '${currencyController.format(product.price, product.currency)} – ${currencyController.format(product.maxPrice, product.currency)}'
          : formatted;
      return LuxeProductCard(
        title: product.name,
        subtitle: seller,
        verified: product.sellerVerified,
        imageUrl: product.images.isNotEmpty ? product.images.first : null,
        coverStyle: product.coverStyle,
        priceText: price,
        compareAtText: product.hasDiscount ? currencyController.format(product.compareAtPrice!, product.currency) : null,
        badge: product.isOnSale ? product.activeCampaign!.badgeLabel : null,
        rating: product.averageRating,
        ratingCount: product.totalRatings,
        heart: WishlistHeartButton(
          productId: product.id,
          variantId: product.variants.isNotEmpty ? product.variants.first.id : '',
        ),
        // A paid digital item cannot be bought in the app yet: no cart icon
        // (the controller guard stays as the second line of defence).
        onAddToCart: (AppFeatures.blocksPurchase(product.type) && product.price > 0) ? null : () => homeController.quickAddToCart(product),
        onTap: () => productController.openProductDetails(product),
      );
    });
  }
}
