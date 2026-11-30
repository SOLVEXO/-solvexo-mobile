import 'package:book_store_app/app/modules/seller_store_profile/controllers/seller_store_profile_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';

class StoreStatsStrip extends StatelessWidget {
  final SellerStoreProfileController c;
  const StoreStatsStrip({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    final line = Container(
      width: 1,
      height: 36,
      color: Theme.of(context).colorScheme.outlineVariant,
    );
    return LuxeSurface(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          StoreStatCell(value: '${c.productCount}', label: 'Products'),
          line,
          StoreStatCell(value: '${c.orderCount}', label: 'Orders'),
          line,
          StoreStatCell(
            value: c.reviewCount == 0 ? '—' : c.rating.toStringAsFixed(1),
            label: 'Rating',
            icon: Icons.star_rounded,
          ),
          line,
          StoreStatCell(value: '${c.reviewCount}', label: 'Reviews'),
        ],
      ),
    );
  }
}

class StoreStatCell extends StatelessWidget {
  final String value;
  final String label;
  final IconData? icon;

  const StoreStatCell({
    super.key,
    required this.value,
    required this.label,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: Luxe.gold),
                const SizedBox(width: 2),
              ],
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: Luxe.serif,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
