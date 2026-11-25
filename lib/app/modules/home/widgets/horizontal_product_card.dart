import 'package:book_store_app/app/data/services/currency_controller.dart';
import 'package:book_store_app/app/modules/category/models/product_model.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HorizontalProductCard extends StatelessWidget {
  final ProductModel prod;
  final Function()? onTap;

  /// Bestsellers: show "N sold" when the server count is at least 10.
  final bool showSold;
  const HorizontalProductCard({super.key, this.onTap, required this.prod, this.showSold = false});

  CurrencyController get currencyController {
    if (!Get.isRegistered<CurrencyController>()) {
      Get.put(CurrencyController(), permanent: true);
    }
    return Get.find<CurrencyController>();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      button: true,
      label: prod.name,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 120,
          margin: const EdgeInsets.only(bottom: 9),
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: cs.outlineVariant.withValues(alpha: .6)),
            boxShadow: Luxe.shadowSoft(dark),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 80,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: LuxeProductCover(
                        title: prod.name,
                        imageUrl: prod.images.isNotEmpty ? prod.images.first : null,
                        style: prod.coverStyle,
                        radius: 12,
                      ),
                    ),
                    if (prod.isOnSale)
                      PositionedDirectional(
                        top: 5,
                        start: 5,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(gradient: Luxe.goldGradient, borderRadius: BorderRadius.circular(99)),
                          child: Text(prod.activeCampaign!.badgeLabel,
                              maxLines: 1, style: const TextStyle(color: Luxe.onGold, fontSize: 8.5, fontWeight: FontWeight.w800)),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(prod.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.5, height: 1.25, fontWeight: FontWeight.w700, color: cs.onSurface)),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            '${'by'.tr} ${prod.sellerName?.isNotEmpty == true ? prod.sellerName! : 'Seller'.tr}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                          ),
                        ),
                        if (prod.sellerVerified) ...[const SizedBox(width: 3), const Icon(Icons.verified_rounded, color: Luxe.royal, size: 12)],
                      ],
                    ),
                    if (showSold && prod.purchaseCount >= 10) ...[
                      const SizedBox(height: 2),
                      Text('${prod.purchaseCount} ${'sold'.tr}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: cs.onSurfaceVariant)),
                    ],
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Obx(() {
                          // Always read the controller (Obx needs an observable), then show Free for 0.
                          final formatted = currencyController.format(prod.price, prod.currency);
                          return Text(
                              prod.price == 0 ? 'Free'.tr : formatted,
                              style: TextStyle(fontFamily: Luxe.serif, fontSize: 15, fontWeight: FontWeight.w700, color: cs.onSurface),
                            );
                        }),
                        // Rating only when there is at least one review.
                        if (prod.totalRatings >= 1) ...[
                          const SizedBox(width: 10),
                          const Icon(Icons.star_rounded, size: 14, color: Luxe.gold),
                          const SizedBox(width: 2),
                          Text(prod.averageRating.toStringAsFixed(1), style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: cs.onSurfaceVariant)),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
