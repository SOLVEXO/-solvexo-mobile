import 'package:book_store_app/app/data/repositories/product_repository.dart';
import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/modules/category/models/product_model.dart';
import 'package:book_store_app/app/modules/home/widgets/product_card.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Products of one platform sale: GET /api/products/products-by-category with
/// `campaignId` (opened from the Home "Shop the sale" button). Loading,
/// error + Retry, empty state and load-more.
class CampaignProductsView extends StatefulWidget {
  const CampaignProductsView({super.key, this.campaignId, this.title, this.repository});
  final String? campaignId;
  final String? title;
  final ProductRepository? repository;

  @override
  State<CampaignProductsView> createState() => _CampaignProductsViewState();
}

class _CampaignProductsViewState extends State<CampaignProductsView> {
  final List<ProductModel> _products = [];
  bool _loading = true, _failed = false, _loadingMore = false;
  int _page = 1, _pages = 1;
  late final String _campaignId;
  late final String _title;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    _campaignId = widget.campaignId ?? (args is Map ? '${args['campaignId'] ?? ''}' : '');
    _title = widget.title ?? (args is Map ? '${args['name'] ?? ''}' : '');
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300) _more();
    });
    _load();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    final r = await (widget.repository ?? ProductRepository()).getProductsByCategory(campaignId: _campaignId, page: 1, limit: 20);
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (r == null) {
        _failed = true;
      } else {
        _products
          ..clear()
          ..addAll(r.products);
        _page = r.page;
        _pages = r.pages;
      }
    });
  }

  Future<void> _more() async {
    if (_loadingMore || _loading || _page >= _pages) return;
    setState(() => _loadingMore = true);
    final r = await (widget.repository ?? ProductRepository()).getProductsByCategory(campaignId: _campaignId, page: _page + 1, limit: 20);
    if (!mounted) return;
    setState(() {
      _loadingMore = false;
      if (r != null) {
        _products.addAll(r.products);
        _page = r.page;
        _pages = r.pages;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: CustomAppBarTwo(title: _title.isEmpty ? 'Deals & Campaigns' : _title),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _failed
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text('Could not load products'.tr, style: TextStyle(color: cs.onSurfaceVariant)),
                    const SizedBox(height: 14),
                    LuxeButton(key: const Key('campaignRetry'), label: 'Retry'.tr, icon: Icons.refresh_rounded, expand: false, onPressed: _load),
                  ]),
                )
              : _products.isEmpty
                  ? Center(child: Text('No products found'.tr, key: const Key('campaignEmpty'), style: TextStyle(color: cs.onSurfaceVariant)))
                  : LayoutBuilder(builder: (context, c) {
                      final cols = c.maxWidth >= 600 ? 3 : 2;
                      final cell = (c.maxWidth - 40 - 12 * (cols - 1)) / cols;
                      return GridView.builder(
                        controller: _scroll,
                        padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 120),
                        itemCount: _products.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          mainAxisExtent: cell * 1.68,
                        ),
                        itemBuilder: (_, i) => ProductCard(product: _products[i], index: i),
                      );
                    }),
    );
  }
}
