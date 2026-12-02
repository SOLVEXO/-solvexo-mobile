import 'package:book_store_app/app/modules/seller/widgets/screen_states.dart';
import 'package:book_store_app/app/modules/seller/widgets/seller_sheet.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Generic bottom-sheet single-select list — used for the product/category
/// pickers across the AI Studio tool forms so those don't each hand-roll one.
class SimplePickerSheet<T> extends StatelessWidget {
  final String title;
  final List<T> items;
  final String Function(T) itemLabel;
  final String? Function(T)? itemSubtitle;

  const SimplePickerSheet({
    super.key,
    required this.title,
    required this.items,
    required this.itemLabel,
    this.itemSubtitle,
  });

  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required List<T> items,
    required String Function(T) itemLabel,
    String? Function(T)? itemSubtitle,
  }) {
    return showSellerSheet<T>(
      SimplePickerSheet<T>(title: title, items: items, itemLabel: itemLabel, itemSubtitle: itemSubtitle),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SellerSheetFrame(
      title: title,
      children: [
        if (items.isEmpty)
          const EmptyMessage(icon: Icons.inventory_2_outlined, title: 'Nothing to show')
        else
          LuxeSurface(
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: cs.outlineVariant),
                  LuxeListItem(
                    key: Key('pick_$i'),
                    title: itemLabel(items[i]),
                    subtitle: itemSubtitle?.call(items[i]),
                    onTap: () => Get.back(result: items[i]),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
