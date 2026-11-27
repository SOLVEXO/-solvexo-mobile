import 'package:book_store_app/app/components/common_image_view.dart';
import 'package:book_store_app/app/modules/seller_settings/controllers/seller_settings_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Hero store card at the top of More. Tapping it opens the store picker when
/// the seller has several stores, otherwise the store profile.
class SellerStoreCard extends StatelessWidget {
  const SellerStoreCard({super.key, required this.controller});
  final SellerSettingsController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Obx(() {
        final name = controller.storeName.value;
        final status = controller.storeStatus.value;
        final plan = controller.plan.value;
        final logo = controller.storeLogo.value;
        final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'S';
        return Semantics(
          button: true,
          label: name.isEmpty ? 'Your store' : name,
          child: GestureDetector(
            onTap: controller.openStoreCard,
            behavior: HitTestBehavior.opaque,
            child: LuxeHeroCard(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(color: const Color(0xFFF7F4EC), borderRadius: BorderRadius.circular(16)),
                      clipBehavior: Clip.antiAlias,
                      alignment: Alignment.center,
                      child: logo.isNotEmpty
                          ? CommonImageView(url: logo, width: 52, height: 52, fit: BoxFit.cover)
                          : Text(initial, style: const TextStyle(fontFamily: Luxe.serif, fontSize: 22, fontWeight: FontWeight.w700, color: Luxe.ink)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(name.isEmpty ? 'Your store' : name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: Luxe.serif, fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white)),
                        if (status.isNotEmpty) Text(status[0].toUpperCase() + status.substring(1), style: const TextStyle(fontSize: 12, color: Luxe.mutedOnDark)),
                      ]),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: Luxe.mutedOnDark, size: 22),
                  ]),
                  if (plan.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    DecoratedBox(
                      decoration: BoxDecoration(color: Luxe.gold.withValues(alpha: .2), borderRadius: BorderRadius.circular(99)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        child: Text(plan, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Luxe.goldLight)),
                      ),
                    ),
                  ],
                ]),
              ),
            ),
          ),
        );
      }),
    );
  }
}

/// One group of the More menu: an eyebrow title and a list of rows.
class SellerMenuSection extends StatelessWidget {
  const SellerMenuSection({super.key, required this.section});
  final SettingsSection section;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(section.header.toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2, color: Luxe.goldDeep)),
        ),
        LuxeSurface(
          child: Column(children: [
            for (var i = 0; i < section.tiles.length; i++) ...[
              if (i > 0) Divider(height: 1, indent: 62, endIndent: 14, color: cs.outlineVariant.withValues(alpha: .6)),
              SellerSectionRow(
                icon: section.tiles[i].icon,
                title: section.tiles[i].title,
                subtitle: section.tiles[i].subtitle,
                trailingText: section.tiles[i].trailing,
                badge: section.tiles[i].badge,
                danger: section.tiles[i].isDanger,
                onTap: section.tiles[i].onTap,
              ),
            ],
          ]),
        ),
      ]),
    );
  }
}
