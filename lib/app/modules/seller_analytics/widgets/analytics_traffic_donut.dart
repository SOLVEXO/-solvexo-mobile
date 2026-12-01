import 'package:get/get.dart';
import 'package:book_store_app/app/data/models/analytics/traffic_source_model.dart';
import 'package:book_store_app/core/theme/base_spacing.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:flutter/material.dart';

final _kSourceColors = <String, Color>{
  'marketplace_search': Luxe.brand,
  'direct_link': Get.theme.colorScheme.onSurface,
  'social_media': Get.theme.colorScheme.onSurfaceVariant,
  'email': const Color(0xFF17A07A),
  'other': Luxe.gold,
};

class AnalyticsTrafficDonut extends StatefulWidget {
  final List<TrafficSourceModel> sources;
  const AnalyticsTrafficDonut({super.key, required this.sources});

  @override
  State<AnalyticsTrafficDonut> createState() => _AnalyticsTrafficDonutState();
}

class _AnalyticsTrafficDonutState extends State<AnalyticsTrafficDonut> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final total = widget.sources.fold<int>(0, (sum, s) => sum + s.count);

    return LuxeSurface(padding: const EdgeInsets.all(16), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Traffic Sources', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14, fontWeight: FontWeight.w700, fontFamily: Luxe.serif)),
          SizedBox(height: BaseSpacing.md),
          if (total == 0)
            Padding(
              padding: EdgeInsets.symmetric(vertical: BaseSpacing.xl),
              child: Center(
                child: Text('No orders in this period', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12, fontWeight: FontWeight.w600)),
              ),
            )
          else
            Row(
              children: [
                SizedBox(
                  width: 120,
                  height: 120,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 32,
                      pieTouchData: PieTouchData(
                        touchCallback: (event, response) {
                          setState(() {
                            _touchedIndex = response?.touchedSection?.touchedSectionIndex ?? -1;
                          });
                        },
                      ),
                      sections: widget.sources.asMap().entries.map((e) {
                        final isTouched = e.key == _touchedIndex;
                        return PieChartSectionData(
                          value: e.value.count.toDouble(),
                          color: _kSourceColors[e.value.source] ?? Theme.of(context).colorScheme.outlineVariant,
                          radius: isTouched ? 24 : 20,
                          showTitle: false,
                        );
                      }).toList(),
                    ),
                  ),
                ),
                SizedBox(width: BaseSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: widget.sources.map((s) => _LegendRow(source: s)).toList(),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  final TrafficSourceModel source;
  const _LegendRow({required this.source});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: BaseSpacing.xxs / 2),
      child: Row(
        children: [
          Container(width: 9, height: 9, decoration: BoxDecoration(color: _kSourceColors[source.source] ?? Theme.of(context).colorScheme.outlineVariant, shape: BoxShape.circle)),
          SizedBox(width: BaseSpacing.xs),
          Expanded(
            child: Text(source.label, overflow: TextOverflow.ellipsis, maxLines: 1, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
          Text('${source.percent.toStringAsFixed(0)}%', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
