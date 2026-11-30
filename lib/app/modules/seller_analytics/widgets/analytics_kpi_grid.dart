import 'package:book_store_app/app/data/models/analytics/analytics_overview_model.dart';
import 'package:book_store_app/utils/currency_formatter.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:flutter/material.dart';

/// KPI cards row — revenue, orders, avg order value, repeat buyers — each
/// with a colored up/down/flat change indicator, matching the reference
/// dashboard's "+28.4% YoY" / "+182 vs last period" style.
class AnalyticsKpiGrid extends StatelessWidget {
  final AnalyticsOverviewModel data;
  const AnalyticsKpiGrid({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final cards = <Widget>[

        // Booked value is what the server compares with the previous
        // period (bookedValueChangePercent); collected is shown under it.
        _KpiCard(
          label: 'Booked value',
          value: CurrencyFormatter.compact(data.bookedValue, data.currency),
          changeText: _percentLabel(data.bookedValueChangePercent, suffix: 'vs last period'),
          isPositive: (data.bookedValueChangePercent ?? 0) >= 0,
        ),
        _KpiCard(
          label: 'Total Orders',
          value: '${data.totalOrders}',
          changeText: data.totalOrdersChange == null
              ? 'No prior data'
              : '${data.totalOrdersChange! >= 0 ? '+' : ''}${data.totalOrdersChange} vs last period',
          isPositive: (data.totalOrdersChange ?? 0) >= 0,
        ),
        _KpiCard(
          label: 'Avg Order Value',
          value: CurrencyFormatter.amount(data.avgOrderValue, data.currency),
          changeText: _percentLabel(data.avgOrderValueChangePercent, suffix: 'vs last period'),
          isPositive: (data.avgOrderValueChangePercent ?? 0) >= 0,
        ),
        _KpiCard(
          label: 'Repeat Buyers',
          value: '${data.repeatBuyerPercent.toStringAsFixed(0)}%',
          changeText: _trendLabel(data.repeatBuyerTrend),
          isPositive: data.repeatBuyerTrend != 'declining',
          isNeutral: data.repeatBuyerTrend == 'flat',
        ),
    ];
    // Two cards per row; each row is as tall as its taller card, so large
    // text never overflows and small text leaves no empty space.
    return Column(
      children: [
        for (var i = 0; i < cards.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: cards[i]),
                const SizedBox(width: 10),
                Expanded(child: i + 1 < cards.length ? cards[i + 1] : const SizedBox.shrink()),
              ],
            ),
          ),
        ],
      ],
    );
  }

  String _percentLabel(double? percent, {required String suffix}) {
    if (percent == null) return 'No prior data';
    return '${percent >= 0 ? '+' : ''}${percent.toStringAsFixed(1)}% $suffix';
  }

  String _trendLabel(String trend) => switch (trend) {
        'improving' => 'Improving',
        'declining' => 'Declining',
        _ => 'Steady',
      };
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final String changeText;
  final bool isPositive;
  final bool isNeutral;

  const _KpiCard({required this.label, required this.value, required this.changeText, required this.isPositive, this.isNeutral = false});

  @override
  Widget build(BuildContext context) {
    // Values and changes are the server's figures, shown as text only.
    return SellerStatCard(label: label, valueText: value, delta: changeText, deltaUp: isNeutral || changeText == 'No prior data' ? null : isPositive);
  }
}
