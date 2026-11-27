import 'package:book_store_app/app/modules/seller/utils/store_currency.dart';
import 'package:book_store_app/app/modules/seller_products/controllers/seller_products_controller.dart';
import 'package:book_store_app/app/modules/seller_products/widgets/product_list_actions.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ProductCard extends StatelessWidget {
  final SellerProduct product;
  final VoidCallback? onEdit;
  final SellerProductsController? controller;

  const ProductCard({super.key, required this.product, this.onEdit, this.controller});

  bool get _canEditStock => product.isPhysical && product.defaultVariantId != null && product.variantCount == 1;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    if (c == null) return _row(context, null, false);
    return Obx(() {
      final selected = c.selectedIds.contains(product.id);
      return _row(context, c, selected);
    });
  }

  Widget _row(BuildContext context, SellerProductsController? c, bool selected) {
    final raw = rawStatusLabel(product);
    final (statusLabel, statusTone) = raw ?? _stockStatus(product.status);
    final url = product.images.isNotEmpty ? product.images.first : (product.image != null && product.image!.isNotEmpty ? product.image : null);
    final scheduled = product.status == ProductStatus.scheduled && product.scheduledAt != null;
    return SellerProductRow(
      title: product.name,
      imageUrl: url,
      selected: selected,
      subtitle: scheduled ? 'Goes live ${DateFormat('MMM d, y · h:mm a').format(product.scheduledAt!)}' : '${product.sold} sold',
      badges: [
        LuxeBadge(product.type, tone: product.type == 'Digital' ? LuxeTone.blue : LuxeTone.gold),
        if (statusLabel.isNotEmpty) LuxeBadge(statusLabel, tone: statusTone),
        if (product.variantCount > 1) LuxeBadge('${product.variantCount} variants', tone: LuxeTone.muted),
      ],
      priceText: product.hasPriceRange
          ? '${StoreCurrency.format(product.minPrice)} - ${StoreCurrency.format(product.maxPrice)}'
          : StoreCurrency.format(product.price),
      stockText: 'Stock ${product.stockLabel}',
      lowStock: product.status == ProductStatus.lowStock || product.status == ProductStatus.outOfStock,
      onPriceTap: c == null || product.hasPriceRange ? null : () => InlineEditSheet.price(c, product),
      onStockTap: c == null || !_canEditStock ? null : () => InlineEditSheet.stock(c, product),
      onLongPress: c == null ? null : () => c.toggleSelect(product.id),
      onTap: c == null ? null : (c.selecting ? () => c.toggleSelect(product.id) : onEdit),
      trailing: c == null ? _EditButton(onTap: onEdit ?? () {}) : _RowMenu(product: product, controller: c, onEdit: onEdit),
      // "Fix now" for listings sent back by Edudeen, with its note.
      footer: product.needsChanges
          ? SellerNoteCard(
              tone: LuxeTone.bad,
              icon: Icons.report_gmailerrorred_rounded,
              text: product.adminNote == null ? 'Edudeen asked for changes.' : 'Edudeen: ${product.adminNote}',
              action: LuxeButton(key: const Key('fixNow'), label: 'Fix now', expand: false, height: 44, onPressed: onEdit),
            )
          : null,
    );
  }

  /// Stock-based badge (hidden for the plain "active" / "all" states).
  static (String, LuxeTone) _stockStatus(ProductStatus s) => switch (s) {
        ProductStatus.active => ('Active', LuxeTone.ok),
        ProductStatus.draft => ('Draft', LuxeTone.muted),
        ProductStatus.scheduled => ('Scheduled', LuxeTone.gold),
        ProductStatus.lowStock => ('Low stock', LuxeTone.warn),
        ProductStatus.outOfStock => ('Out of stock', LuxeTone.bad),
        _ => ('', LuxeTone.muted),
      };
}

class _RowMenu extends StatelessWidget {
  const _RowMenu({required this.product, required this.controller, this.onEdit});
  final SellerProduct product;
  final SellerProductsController controller;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.busyIds.contains(product.id)) {
        return const SizedBox(width: 44, height: 44, child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(strokeWidth: 2, color: Luxe.goldDeep)));
      }
      return PopupMenuButton<String>(
        key: Key('menu_${product.id}'),
        tooltip: 'Actions',
        style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        color: Theme.of(context).colorScheme.surface,
        onSelected: (v) async {
          switch (v) {
            case 'edit':
              onEdit?.call();
            case 'price':
              await InlineEditSheet.price(controller, product);
            case 'stock':
              await InlineEditSheet.stock(controller, product);
            case 'duplicate':
              await controller.duplicate(product);
            case 'activate':
            case 'deactivate':
              final skipped = await controller.setActive([product.id], active: v == 'activate');
              if (skipped.isNotEmpty) await showSkipped(skipped);
            case 'premium':
              await PremiumOfferSheet.open(controller, product);
            case 'premium_off':
              final skipped = await controller.setOffer([product.id], 'premium_off');
              if (skipped.isNotEmpty) await showSkipped(skipped);
            case 'sale':
              await Get.toNamed(Routes.sellerPlatformSales);
            case 'course':
              await Get.toNamed(Routes.sellerCourseBuilder, arguments: {'productId': product.id, 'name': product.name});
          }
        },
        itemBuilder: (_) => [
          const PopupMenuItem(value: 'edit', child: Text('Edit')),
          if (product.isCourse) const PopupMenuItem(value: 'course', child: Text('Course content')),
          const PopupMenuItem(value: 'price', child: Text('Edit price')),
          if (product.isPhysical && product.defaultVariantId != null && product.variantCount == 1)
            const PopupMenuItem(value: 'stock', child: Text('Edit stock')),
          const PopupMenuItem(value: 'duplicate', child: Text('Duplicate as draft')),
          if (product.canActivate) const PopupMenuItem(value: 'activate', child: Text('Activate')),
          if (product.isLive) const PopupMenuItem(value: 'deactivate', child: Text('Deactivate')),
          PopupMenuItem(value: 'premium', child: Text(product.inPremium ? 'Premium offer (${product.premiumPercent}%)' : 'Add to Premium')),
          if (product.inPremium) const PopupMenuItem(value: 'premium_off', child: Text('Remove from Premium')),
          const PopupMenuItem(value: 'sale', child: Text('Platform sales')),
        ],
      );
    });
  }
}

// ── Edit button ──────────────────────────────────────────────────────────────
class _EditButton extends StatelessWidget {
  final VoidCallback onTap;

  const _EditButton({required this.onTap});

  @override
  Widget build(BuildContext context) =>
      LuxeButton(label: 'Edit', expand: false, height: 44, style: LuxeButtonStyle.ghost, onPressed: onTap);
}
