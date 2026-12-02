import 'package:book_store_app/app/data/models/analytics/top_product_analytics_model.dart';
import 'package:book_store_app/core/theme/base_spacing.dart';
import 'package:book_store_app/utils/currency_formatter.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:flutter/material.dart';

class AnalyticsTopProductsCard extends StatelessWidget {
  final List<TopProductAnalyticsModel> products;
  final String? currency;
  const AnalyticsTopProductsCard({super.key, required this.products, this.currency});

  @override
  Widget build(BuildContext context) {
    return LuxeSurface(padding: const EdgeInsets.all(16), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Top Products by Revenue', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14, fontWeight: FontWeight.w700, fontFamily: Luxe.serif)),
          SizedBox(height: BaseSpacing.sm),
          if (products.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: BaseSpacing.md),
              child: Text('No product sales in this period', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12, fontWeight: FontWeight.w600)),
            )
          else
            ...products.asMap().entries.map((e) => _ProductRow(rank: e.key + 1, product: e.value, currency: currency)),
        ],
      ),
    );
  }
}

class _ProductRow extends StatelessWidget {
  final int rank;
  final TopProductAnalyticsModel product;
  final String? currency;
  const _ProductRow({required this.rank, required this.product, this.currency});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: BaseSpacing.xs + 1),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(color: Luxe.brand.withOpacity(0.1), shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text('$rank', style: TextStyle(color: Luxe.brand, fontSize: 12, fontWeight: FontWeight.w800)),
          ),
          SizedBox(width: BaseSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, overflow: TextOverflow.ellipsis, maxLines: 1, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12, fontWeight: FontWeight.w600)),
                Text('${product.orderCount} ${product.orderCount == 1 ? 'order' : 'orders'}', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          Text(CurrencyFormatter.amount(product.revenue, currency, decimals: 0), style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
