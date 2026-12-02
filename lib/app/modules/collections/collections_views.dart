import 'package:book_store_app/app/components/buyer_states.dart';
import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/config/app_config.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/app/data/repositories/collections_repository.dart';
import 'package:book_store_app/app/modules/category/models/product_model.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/utils/money.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Which shelf a [ShelfView] shows. Route args: {'kind': ShelfKind.name, 'slug': ...}.
enum ShelfKind { bundle, picks, learningPath }

/// Bundle / curated picks / learning path page (R2 deep-link targets:
/// /bundles/:slug, /picks/:slug, /learning-paths/:slug). Prices are the
/// server's (bundleQuote); nothing is calculated here.
class ShelfView extends StatefulWidget {
  const ShelfView({super.key, this.kind, this.slug, this.repo});
  final ShelfKind? kind;
  final String? slug;
  final CollectionsRepository? repo;

  @override
  State<ShelfView> createState() => _ShelfViewState();
}

class _ShelfViewState extends State<ShelfView> {
  late final CollectionsRepository _repo = widget.repo ?? CollectionsRepository();
  late final Map _args = Get.arguments is Map ? Get.arguments as Map : const {};
  late final ShelfKind _kind = widget.kind ?? ShelfKind.values.firstWhere((k) => k.name == _args['kind'], orElse: () => ShelfKind.picks);
  late final String _slug = widget.slug ?? '${_args['slug'] ?? ''}';
  Map? _data;
  bool _loading = true, _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final d = switch (_kind) {
        ShelfKind.bundle => await _repo.bundle(_slug),
        ShelfKind.picks => await _repo.picks(_slug),
        ShelfKind.learningPath => await _repo.learningPath(_slug),
      };
      if (mounted) setState(() => _data = d);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
    if (mounted) setState(() => _loading = false);
  }

  String get _fallbackTitle => switch (_kind) {
        ShelfKind.bundle => 'Bundle'.tr,
        ShelfKind.picks => 'Picks'.tr,
        ShelfKind.learningPath => 'Learning path'.tr,
      };

  static List<ProductModel> _products(Object? list) =>
      (list as List? ?? []).whereType<Map>().map((m) => ProductModel.fromJson(Map<String, dynamic>.from(m))).toList();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final d = _data;
    Widget body;
    if (_loading) {
      body = const BuyerSkeleton(rows: 4);
    } else if (_failed) {
      body = BuyerError(message: 'Could not load this page.'.tr, onRetry: _load);
    } else if (d == null) {
      body = BuyerEmpty(icon: Icons.link_off_rounded, title: 'This page is not available'.tr);
    } else {
      final children = <Widget>[
        if ((d['subtitle'] ?? '').toString().isNotEmpty)
          Text('${d['subtitle']}', style: TextStyle(fontFamily: Luxe.serif, fontSize: 17, fontWeight: FontWeight.w600, color: cs.onSurface)),
        if ((d['ageLabel'] ?? '').toString().isNotEmpty)
          Padding(padding: const EdgeInsets.only(top: 6), child: Align(alignment: AlignmentDirectional.centerStart, child: LuxeBadge('${d['ageLabel']}'))),
        if ((d['description'] ?? '').toString().isNotEmpty)
          Padding(padding: const EdgeInsets.only(top: 10), child: Text('${d['description']}', style: TextStyle(fontSize: 14, height: 1.45, color: cs.onSurface))),
        const SizedBox(height: 16),
      ];
      if (_kind == ShelfKind.bundle) {
        // Prices are the server's bundleQuote; nothing is calculated here.
        children.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: LuxeHeroCard(
            key: const Key('bundlePrice'),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(Money.format(d['bundlePrice'] as num?, d['currency'] as String?), style: const TextStyle(fontFamily: Luxe.serif, fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 4),
              Text('${'Instead of'.tr} ${Money.format(d['totalPrice'] as num?, d['currency'] as String?)} · ${'You save'.tr} ${Money.format(d['savings'] as num?, d['currency'] as String?)}', style: const TextStyle(fontSize: 12, height: 1.4, color: Luxe.mutedOnDark)),
              if (d['storeName'] != null) ...[
                const SizedBox(height: 8),
                Text('${d['storeName']}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Luxe.goldLight)),
              ],
            ]),
          ),
        ));
        children.add(Text('Buy all items in one order from this store to get the bundle price.'.tr, style: TextStyle(fontSize: 12, height: 1.4, color: cs.onSurfaceVariant)));
        children.add(const SizedBox(height: 12));
        children.addAll(_products(d['products']).map(_tile));
      } else if (_kind == ShelfKind.learningPath) {
        final steps = (d['steps'] as List? ?? []).whereType<Map>().toList();
        if (steps.isEmpty) children.add(BuyerEmpty(icon: Icons.route_outlined, title: 'Nothing here yet'.tr));
        for (var i = 0; i < steps.length; i++) {
          children.add(Padding(
            padding: const EdgeInsets.only(top: 22, bottom: 8),
            child: Row(children: [
              Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(gradient: Luxe.goldGradient, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: const Icon(Icons.route_outlined, size: 16, color: Luxe.onGold),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text('${'Step'.tr} ${i + 1}: ${steps[i]['title'] ?? ''}', style: TextStyle(fontFamily: Luxe.serif, fontSize: 17, fontWeight: FontWeight.w600, color: cs.onSurface))),
            ]),
          ));
          if ((steps[i]['note'] ?? '').toString().isNotEmpty) {
            children.add(Padding(padding: const EdgeInsets.only(bottom: 8), child: Text('${steps[i]['note']}', style: TextStyle(fontSize: 12, height: 1.4, color: cs.onSurfaceVariant))));
          }
          children.addAll(_products(steps[i]['products']).map(_tile));
        }
      } else {
        final ps = _products(d['products']);
        if (ps.isEmpty) children.add(BuyerEmpty(icon: Icons.collections_bookmark_outlined, title: 'Nothing here yet'.tr));
        children.addAll(ps.map(_tile));
      }
      body = ListView(padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 32), children: children);
    }
    return Scaffold(appBar: CustomAppBarTwo(title: '${d?['title'] ?? d?['name'] ?? _fallbackTitle}'), body: body);
  }

  /// Product row. A paid digital item shows the "not available" note and has
  /// no purchase action here (the row only opens the product page).
  Widget _tile(ProductModel p) {
    final cs = Theme.of(context).colorScheme;
    final blocked = AppFeatures.blocksPurchase(p.type) && p.price > 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: () => Get.toNamed(Routes.productDetailsView, arguments: {'productId': p.id}),
        behavior: HitTestBehavior.opaque,
        child: LuxeSurface(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            SizedBox(width: 60, height: 60, child: LuxeProductCover(title: p.name, imageUrl: p.images.isEmpty ? null : p.images.first, radius: 14)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: cs.onSurface)),
                if (p.currency != null) Text(p.price == 0 ? 'Free'.tr : Money.format(p.price, p.currency), style: TextStyle(fontFamily: Luxe.serif, fontSize: 15, fontWeight: FontWeight.w600, color: cs.onSurface)),
                if (blocked) Padding(padding: const EdgeInsets.only(top: 2), child: Text(AppFeatures.digitalUnavailableMessage.tr, style: TextStyle(fontSize: 12, height: 1.3, color: cs.onSurfaceVariant))),
              ]),
            ),
            Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
          ]),
        ),
      ),
    );
  }
}

/// All learning paths (/learning-paths).
class LearningPathsView extends StatefulWidget {
  const LearningPathsView({super.key, this.repo});
  final CollectionsRepository? repo;

  @override
  State<LearningPathsView> createState() => _LearningPathsViewState();
}

class _LearningPathsViewState extends State<LearningPathsView> {
  late final CollectionsRepository _repo = widget.repo ?? CollectionsRepository();
  List<Map>? _items;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _items = null;
      _failed = false;
    });
    try {
      final r = await _repo.learningPaths();
      if (mounted) setState(() => _items = r);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (_failed) {
      body = BuyerError(message: 'Could not load this page.'.tr, onRetry: _load);
    } else if (_items == null) {
      body = const BuyerSkeleton(rows: 4);
    } else if (_items!.isEmpty) {
      body = BuyerEmpty(icon: Icons.route_outlined, title: 'No learning paths yet'.tr);
    } else {
      body = ListView(padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 32), children: [
        for (final p in _items!)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: LuxeSurface(
              child: LuxeListItem(
                title: '${p['title'] ?? ''}',
                subtitle: [p['ageLabel'], if (p['stepCount'] != null) '${p['stepCount']} ${'steps'.tr}'].whereType<Object>().join(' · '),
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: Luxe.gold.withValues(alpha: .16), borderRadius: BorderRadius.circular(13)),
                  child: const Icon(Icons.route_outlined, size: 20, color: Luxe.goldDeep),
                ),
                onTap: () => Get.toNamed(Routes.shelf, arguments: {'kind': ShelfKind.learningPath.name, 'slug': p['slug']}),
              ),
            ),
          ),
      ]);
    }
    return Scaffold(appBar: CustomAppBarTwo(title: 'Learning paths'.tr), body: body);
  }
}
