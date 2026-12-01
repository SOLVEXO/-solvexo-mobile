import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/utils/money.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Staged filter/sort selection produced when "Apply" is tapped — the caller
/// decides what to do with it (persist into its own controller state, refetch
/// from the server, etc.). This widget never talks to a controller directly,
/// which is what lets the same sheet back Home and Subcategory browsing.
class ProductFilterResult {
  final double minPrice;
  final double maxPrice;
  final double rating;
  final String sort;
  const ProductFilterResult({
    required this.minPrice,
    required this.maxPrice,
    required this.rating,
    required this.sort,
  });
}

/// Price limits for the filter: the API filters on the listed (PKR) variant
/// price and sends no limits of its own, so the range is a sensible PKR
/// default that grows to fit the dearest product the catalogue returns.
class PriceBounds {
  PriceBounds._();
  static const double min = 0;
  static const double defaultMax = 20000;
  static const String currency = 'PKR';

  /// Smallest "round" max (nearest 1,000) that covers [highest].
  static double maxFor(double highest) => highest <= defaultMax ? defaultMax : (highest / 1000).ceilToDouble() * 1000;
}

class _SortOption {
  final String value;
  final String label;
  const _SortOption(this.value, this.label);
}

const List<_SortOption> _sortOptions = [
  _SortOption('newest', 'Newest'),
  _SortOption('price_asc', 'Price: Low to High'),
  _SortOption('price_desc', 'Price: High to Low'),
  _SortOption('rating', 'Top Rated'),
];

/// Product price/rating/sort filter sheet, shared by Home and Subcategory
/// browsing. Every value is passed in and every change is reported back via
/// [onApply]/[onReset] — this widget holds no product-fetching state of its
/// own, so any screen with a price range + rating + sort can reuse it.
class ProductFilterBottomSheet extends StatefulWidget {
  final double minBound;
  final double maxBound;
  final double initialMinPrice;
  final double initialMaxPrice;
  final double initialRating;
  final String initialSort;

  final ValueChanged<ProductFilterResult> onApply;
  final VoidCallback onReset;

  const ProductFilterBottomSheet({
    super.key,
    this.minBound = 0,
    this.maxBound = PriceBounds.defaultMax,
    required this.initialMinPrice,
    required this.initialMaxPrice,
    required this.initialRating,
    required this.initialSort,
    required this.onApply,
    required this.onReset,
  });

  @override
  State<ProductFilterBottomSheet> createState() => _ProductFilterBottomSheetState();
}

class _ProductFilterBottomSheetState extends State<ProductFilterBottomSheet> {
  late double _minPrice;
  late double _maxPrice;
  late double _rating;
  late String _sort;

  static const List<double> _ratings = [1, 2, 3, 4, 5];

  @override
  void initState() {
    super.initState();
    _minPrice = widget.initialMinPrice;
    _maxPrice = widget.initialMaxPrice;
    _rating = widget.initialRating;
    _sort = widget.initialSort;
  }

  int get _activeCount {
    int count = 0;
    if (_rating > 0) count++;
    if (_minPrice > widget.minBound || _maxPrice < widget.maxBound) count++;
    return count;
  }

  void _reset() {
    widget.onReset();
    Get.back();
  }

  void _apply() {
    widget.onApply(
      ProductFilterResult(
        minPrice: _minPrice,
        maxPrice: _maxPrice,
        rating: _rating,
        sort: _sort,
      ),
    );
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      // Max 85% of screen height — scrollable when content overflows
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 44,
            height: 5,
            margin: const EdgeInsets.only(top: 10, bottom: 14),
            decoration: BoxDecoration(color: cs.outlineVariant, borderRadius: BorderRadius.circular(9)),
          ),

          // Header
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 12, 0),
            child: Row(
              children: [
                Text('Filters'.tr, style: TextStyle(fontFamily: Luxe.serif, fontSize: 17, fontWeight: FontWeight.w600, color: cs.onSurface)),
                const SizedBox(width: 10),
                if (_activeCount > 0) LuxeBadge('$_activeCount'),
                const Spacer(),
                TextButton(
                  style: TextButton.styleFrom(minimumSize: const Size(44, 44), foregroundColor: Luxe.goldDeep),
                  onPressed: _activeCount > 0 ? _reset : null,
                  child: Text('Reset all'.tr, style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
          Divider(color: cs.outlineVariant, height: 1),

          // Scrollable content
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsetsDirectional.fromSTEB(24, 22, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionTitle(title: 'Sort By'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _sortOptions
                        .map((opt) => LuxeChip(label: opt.label.tr, selected: _sort == opt.value, onTap: () => setState(() => _sort = opt.value)))
                        .toList(),
                  ),
                  const SizedBox(height: 26),

                  const _SectionTitle(title: 'Price Range'),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _PriceTag(label: 'Min', value: Money.format(_minPrice, PriceBounds.currency)),
                      _PriceTag(label: 'Max', value: Money.format(_maxPrice, PriceBounds.currency), end: true),
                    ],
                  ),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: Luxe.gold,
                      inactiveTrackColor: cs.outlineVariant,
                      thumbColor: Luxe.goldLight,
                      overlayColor: Luxe.gold.withValues(alpha: .16),
                      rangeThumbShape: const RoundRangeSliderThumbShape(enabledThumbRadius: 11, elevation: 3),
                      trackHeight: 5,
                    ),
                    child: RangeSlider(
                      min: widget.minBound,
                      max: widget.maxBound,
                      divisions: ((widget.maxBound - widget.minBound) / 250).round().clamp(1, 400),
                      values: RangeValues(_minPrice, _maxPrice),
                      onChanged: (v) => setState(() {
                        _minPrice = v.start;
                        _maxPrice = v.end;
                      }),
                    ),
                  ),
                  const SizedBox(height: 22),

                  const _SectionTitle(title: 'Customer Rating'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      LuxeChip(label: 'Any'.tr, selected: _rating == 0, onTap: () => setState(() => _rating = 0)),
                      ..._ratings.map(
                        (r) => LuxeChip(
                          label: '${r.toInt()}+',
                          icon: Icons.star_rounded,
                          selected: _rating == r,
                          onTap: () => setState(() => _rating = r),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 26),
                ],
              ),
            ),
          ),

          // Apply button (pinned to bottom)
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(24, 8, 24, MediaQuery.of(context).padding.bottom + 20),
            child: LuxeButton(
              label: _activeCount > 0 ? '${'Apply Filters'.tr} ($_activeCount)' : 'Apply Filters'.tr,
              onPressed: _apply,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(title.tr.toUpperCase(),
        style: const TextStyle(fontSize: 12, letterSpacing: 1.6, fontWeight: FontWeight.w600, color: Luxe.goldDeep));
  }
}

class _PriceTag extends StatelessWidget {
  final String label;
  final String value;
  final bool end;
  const _PriceTag({required this.label, required this.value, this.end = false});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: end ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(label.tr, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
        Text(value, style: TextStyle(fontFamily: Luxe.serif, fontSize: 22, fontWeight: FontWeight.w600, color: cs.onSurface)),
      ],
    );
  }
}
