import 'package:book_store_app/app/components/common_image_view.dart';
import 'package:book_store_app/app/modules/category/models/product_model.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Store trust card: logo, store name, a Verified badge when the seller is
/// verified, and a "Visit Store" pill when the store has a slug.
class SellerStoreCard extends StatelessWidget {
  final ProductModel product;
  const SellerStoreCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final String? slug = product.storeSlug;
    final String? name = product.storeName;
    final String? logo = product.storeLogo;
    final String? sellerName = product.sellerName;
    final String displayName = (name != null && name.isNotEmpty)
        ? name
        : (sellerName != null && sellerName.isNotEmpty)
            ? sellerName
            : 'Store'.tr;
    final String initials = displayName.trim().isNotEmpty ? displayName.trim()[0].toUpperCase() : 'S';
    final bool canVisit = slug != null && slug.isNotEmpty;

    return Semantics(
      button: canVisit,
      label: canVisit ? '${'Sold by'.tr} $displayName, ${'Visit Store'.tr}' : '${'Sold by'.tr} $displayName',
      child: GestureDetector(
        onTap: canVisit ? () => Get.toNamed(Routes.sellerStorefront, arguments: slug) : null,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: cs.outlineVariant.withValues(alpha: .7)),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: logo != null && logo.isNotEmpty
                    ? CommonImageView(url: logo, height: 44, width: 44, fit: BoxFit.cover)
                    : Container(
                        height: 44,
                        width: 44,
                        decoration: const BoxDecoration(gradient: Luxe.goldGradient),
                        alignment: Alignment.center,
                        child: Text(initials, style: const TextStyle(fontFamily: Luxe.serif, fontSize: 20, fontWeight: FontWeight.w800, color: Luxe.onGold)),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Sold by'.tr, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                    Text(displayName, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: cs.onSurface)),
                    if (product.sellerVerified) ...[
                      const SizedBox(height: 4),
                      LuxeBadge('Verified'.tr, tone: LuxeTone.blue, icon: Icons.verified_rounded),
                    ],
                  ],
                ),
              ),
              if (canVisit)
                Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), border: Border.all(color: Luxe.gold, width: 1.4)),
                  child: Text('Visit Store'.tr, style: const TextStyle(color: Luxe.goldDeep, fontWeight: FontWeight.w800, fontSize: 12)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
