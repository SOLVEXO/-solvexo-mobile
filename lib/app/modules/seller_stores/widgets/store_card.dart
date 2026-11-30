import 'package:book_store_app/app/data/models/common_models/store_status_style.dart';
import 'package:book_store_app/app/modules/seller_stores/controllers/seller_stores_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/utils/money.dart';
import 'package:flutter/material.dart';

/// One store in the picker. Counts and sales come from the server as sent.
class StoreCard extends StatelessWidget {
  final SellerStore store;
  final VoidCallback onOpen;

  const StoreCard({super.key, required this.store, required this.onOpen});

  LuxeTone get _tone => switch (store.status) {
        'active' => LuxeTone.ok,
        'pending' => LuxeTone.warn,
        'rejected' || 'suspended' => LuxeTone.bad,
        _ => LuxeTone.muted,
      };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final initial = store.name.isEmpty ? 'S' : store.name.characters.first.toUpperCase();
    return LuxeSurface(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: cs.primaryContainer,
              image: store.logo.isNotEmpty ? DecorationImage(image: NetworkImage(store.logo), fit: BoxFit.cover) : null,
            ),
            alignment: Alignment.center,
            child: store.logo.isNotEmpty
                ? null
                : Text(initial, style: TextStyle(fontFamily: Luxe.serif, fontSize: 20, fontWeight: FontWeight.w600, color: cs.onPrimaryContainer)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(store.name, style: TextStyle(fontFamily: Luxe.serif, fontSize: 17, fontWeight: FontWeight.w600, color: cs.onSurface)),
              if (store.category.isNotEmpty) Text(store.category, style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant)),
            ]),
          ),
          const SizedBox(width: 8),
          LuxeBadge(storeStatusStyle(store.status).shortLabel, tone: _tone),
        ]),
        const SizedBox(height: 12),
        Wrap(spacing: 18, runSpacing: 4, children: [
          Text('${store.productCount} products', style: TextStyle(fontSize: 13, color: cs.onSurface)),
          Text('${Money.usd(store.totalSales, decimals: 0)} sales', style: TextStyle(fontSize: 13, color: cs.onSurface)),
        ]),
        const SizedBox(height: 14),
        LuxeButton(key: Key('open_${store.id}'), label: 'Open store', height: 48, onPressed: onOpen),
      ]),
    );
  }
}
