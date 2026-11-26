import 'package:book_store_app/app/modules/storefront/controllers/seller_storefront_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/utils/app_format.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Type chips (All / Physical / Digital), an optional tag row and a sort
/// chip (Luxe). Digital products are still listed; only purchase is gated.
class StorefrontFilterBar extends StatelessWidget {
  final SellerStorefrontController c;
  const StorefrontFilterBar({super.key, required this.c});

  static const _types = ['all', 'physical', 'digital'];
  static const _typeLabels = {'all': 'All', 'physical': 'Physical', 'digital': 'Digital'};
  static const _typeIcons = {
    'all': Icons.apps_rounded,
    'physical': Icons.inventory_2_outlined,
    'digital': Icons.cloud_download_outlined,
  };
  static const _sortShortLabels = {
    'newest': 'Newest',
    'price_asc': 'Price ↑',
    'price_desc': 'Price ↓',
    'best_rated': 'Top Rated',
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: Obx(() {
                    final selectedType = c.selectedType.value;
                    return ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _types.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) => LuxeChip(
                        label: _typeLabels[_types[i]]!.tr,
                        icon: _typeIcons[_types[i]],
                        selected: selectedType == _types[i],
                        onTap: () => c.setType(_types[i]),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(width: 8),
              Obx(() => LuxeChip(
                    label: (_sortShortLabels[c.sort.value] ?? 'Sort').tr,
                    icon: Icons.swap_vert_rounded,
                    selected: false,
                    onTap: () => _showSortSheet(context),
                  )),
            ],
          ),
          Obx(() {
            if (c.filterTags.isEmpty) return const SizedBox.shrink();
            final tags = c.filterTags.toList();
            final selectedTag = c.selectedTag.value;
            return SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: tags.length + 1,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final tag = i == 0 ? 'all' : tags[i - 1];
                  return LuxeChip(label: i == 0 ? 'All tags'.tr : AppFormat.ltr('#$tag'), selected: selectedTag == tag, onTap: () => c.setTag(tag));
                },
              ),
            );
          }),
        ],
      ),
    );
  }

  void _showSortSheet(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    showModalBottomSheet(
      context: context,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: cs.outlineVariant, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 16),
              Text('Sort products by'.tr, style: TextStyle(fontFamily: Luxe.serif, fontSize: 17, fontWeight: FontWeight.w600, color: cs.onSurface)),
              const SizedBox(height: 14),
              ...SellerStorefrontController.sortLabels.entries.map(
                (e) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Obx(() => LuxeOptionCard(
                        selected: c.sort.value == e.key,
                        onTap: () {
                          c.setSort(e.key);
                          Navigator.pop(context);
                        },
                        child: Text(e.value.tr, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: cs.onSurface)),
                      )),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
