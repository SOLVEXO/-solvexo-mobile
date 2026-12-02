import 'package:book_store_app/app/data/models/marketing/coupon_model.dart';
import 'package:book_store_app/app/modules/seller/utils/store_currency.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CouponCard extends StatelessWidget {
  final CouponModel coupon;
  final VoidCallback onEdit;
  final VoidCallback onToggleActive;
  final VoidCallback onDelete;

  const CouponCard({super.key, required this.coupon, required this.onEdit, required this.onToggleActive, required this.onDelete});

  bool get _isLive => coupon.isActive && !coupon.isExpired;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final muted = TextStyle(fontSize: 12, color: cs.onSurfaceVariant);
    return GestureDetector(
      onTap: onEdit,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: _isLive ? Luxe.gold : cs.outlineVariant.withValues(alpha: .7), width: _isLive ? 1.4 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: _isLive ? Luxe.gold.withValues(alpha: .2) : cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(10)),
                    child: Text(coupon.code, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: .6, color: _isLive ? Luxe.goldDeep : cs.onSurfaceVariant)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(coupon.discountLabel, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: Luxe.serif, fontSize: 16, fontWeight: FontWeight.w600, color: _isLive ? cs.onSurface : cs.onSurfaceVariant))),
                LuxeBadge(_isLive ? 'Active' : (coupon.isExpired ? 'Expired' : 'Inactive'), tone: _isLive ? LuxeTone.ok : (coupon.isExpired ? LuxeTone.bad : LuxeTone.muted)),
                PopupMenuButton<String>(
                  tooltip: 'Actions',
                  style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
                  icon: Icon(Icons.more_vert_rounded, size: 20, color: cs.onSurfaceVariant),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  onSelected: (v) {
                    if (v == 'edit') onEdit();
                    if (v == 'toggle') onToggleActive();
                    if (v == 'delete') onDelete();
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'toggle', child: Text(coupon.isActive ? 'Deactivate' : 'Activate')),
                    const PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: Color(0xFFDE4560)))),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Wrap(
                spacing: 14,
                runSpacing: 4,
                children: [
                  Text(coupon.usageLimit != null ? '${coupon.usageCount}/${coupon.usageLimit} used' : '${coupon.usageCount} used', style: muted),
                  if (coupon.minOrderAmount != null) Text('Min ${StoreCurrency.format(coupon.minOrderAmount)}', style: muted),
                  if (coupon.expiresAt != null)
                    Text(
                      '${coupon.isExpired ? 'Expired' : 'Expires'} ${DateFormat('MMM d, yyyy').format(coupon.expiresAt!)}',
                      style: muted.copyWith(color: coupon.isExpired ? const Color(0xFFDE4560) : cs.onSurfaceVariant),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
