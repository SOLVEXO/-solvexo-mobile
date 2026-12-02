import 'package:book_store_app/app/components/common_image_view.dart';
import 'package:book_store_app/app/data/models/storefront/store_list_item_model.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Full-width store row (Luxe) — used by the Stores browse screen and the
/// Search view's "Stores" result tab. Opens the buyer storefront via `slug`.
class StoreCard extends StatelessWidget {
  final StoreListItemModel store;
  const StoreCard({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final muted = TextStyle(fontSize: 12, color: cs.onSurfaceVariant);
    final initial = store.name.trim().isEmpty ? '?' : store.name.trim().characters.first.toUpperCase();
    return Semantics(
      button: true,
      label: store.name,
      child: GestureDetector(
        onTap: () => Get.toNamed(Routes.sellerStorefront, arguments: {'slug': store.slug}),
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: cs.outlineVariant.withValues(alpha: .7)),
            boxShadow: Luxe.shadowSoft(false),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(gradient: Luxe.goldGradient, borderRadius: BorderRadius.circular(18)),
                clipBehavior: Clip.antiAlias,
                alignment: Alignment.center,
                child: (store.logo ?? '').isNotEmpty
                    ? CommonImageView(url: store.logo, width: 56, height: 56, fit: BoxFit.cover)
                    : Text(initial, style: const TextStyle(fontFamily: Luxe.serif, fontSize: 22, fontWeight: FontWeight.w600, color: Luxe.onGold)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(store.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: Luxe.serif, fontSize: 17, fontWeight: FontWeight.w600, color: cs.onSurface)),
                    if ((store.description ?? '').trim().isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(store.description!, maxLines: 1, overflow: TextOverflow.ellipsis, style: muted),
                      ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 12,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.star_rounded, size: 14, color: Luxe.gold),
                          const SizedBox(width: 3),
                          Text(store.averageRating > 0 ? '${store.averageRating.toStringAsFixed(1)} (${store.reviewCount})' : 'New'.tr, style: muted),
                        ]),
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.people_outline_rounded, size: 14, color: cs.onSurfaceVariant),
                          const SizedBox(width: 3),
                          Text('${store.followersCount}', style: muted),
                        ]),
                        if (store.productCount != null && store.productCount! > 0)
                          Text('${store.productCount} ${(store.productCount == 1 ? 'product' : 'products').tr}', style: muted),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
