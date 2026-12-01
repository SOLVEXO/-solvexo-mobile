import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/app/components/common_image_view.dart';
import 'package:book_store_app/app/data/repositories/seller_product_repository.dart';
import 'package:book_store_app/app/modules/seller_store_profile/controllers/seller_store_profile_controller.dart';
import 'package:book_store_app/core/theme/base_spacing.dart';
import 'package:book_store_app/app/modules/seller/utils/store_currency.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Checkbox picker + simple reorder (up/down, no drag-and-drop) for the
/// storefront's pinned products — fetches a single, reasonably large page of
/// the seller's own inventory via [SellerProductRepository.fetchStoreInventory]
/// rather than building full pagination into this picker.
class StorePinnedProductsSheet extends StatefulWidget {
  final SellerStoreProfileController controller;

  const StorePinnedProductsSheet({super.key, required this.controller});

  static void show(
    BuildContext context,
    SellerStoreProfileController controller,
  ) {
    Get.bottomSheet(
      StorePinnedProductsSheet(controller: controller),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  State<StorePinnedProductsSheet> createState() =>
      _StorePinnedProductsSheetState();
}

class _StorePinnedProductsSheetState extends State<StorePinnedProductsSheet> {
  final _repo = SellerProductRepository();

  bool _isLoading = true;
  bool _isSaving = false;
  bool _hasMore = false;
  List<Map<String, dynamic>> _products = const [];
  List<String> _selected = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final storeId = widget.controller.store.value?.id ?? '';
    if (storeId.isEmpty) {
      setState(() => _isLoading = false);
      return;
    }
    final result = await _repo.fetchStoreInventory(
      storeId: storeId,
      limit: 100,
    );
    final pinned = widget.controller.store.value?.pinnedProductIds ?? const [];
    setState(() {
      _products = result.products;
      _hasMore = result.hasMore;
      _selected = pinned
          .where((id) => _products.any((p) => p['productId'] == id))
          .toList();
      _isLoading = false;
    });
  }

  void _toggle(String id) {
    setState(() {
      if (_selected.contains(id)) {
        _selected.remove(id);
      } else {
        _selected.add(id);
      }
    });
  }

  void _moveUp(int selectedIndex) {
    if (selectedIndex <= 0) return;
    setState(() {
      final item = _selected.removeAt(selectedIndex);
      _selected.insert(selectedIndex - 1, item);
    });
  }

  void _moveDown(int selectedIndex) {
    if (selectedIndex >= _selected.length - 1) return;
    setState(() {
      final item = _selected.removeAt(selectedIndex);
      _selected.insert(selectedIndex + 1, item);
    });
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    final ok = await widget.controller.savePinnedProducts(_selected);
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (ok) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    // Selected items shown first, in selection order; the rest follow.
    final ordered = [
      ..._selected.map(
        (id) => _products.firstWhere(
          (p) => p['productId'] == id,
          orElse: () => {'productId': id, 'name': 'Product'},
        ),
      ),
      ..._products.where((p) => !_selected.contains(p['productId'])),
    ];

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.only(top: BaseSpacing.sm),
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    BaseSpacing.lg,
                    BaseSpacing.md,
                    BaseSpacing.lg,
                    BaseSpacing.xxs,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text('Pinned Products', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 15, fontWeight: FontWeight.bold)),
                      ),
                      Text('${_selected.length} selected', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                if (_hasMore)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      BaseSpacing.lg,
                      0,
                      BaseSpacing.lg,
                      BaseSpacing.xs,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Showing your first 100 products.', style: TextStyle(color: Theme.of(context).colorScheme.surfaceContainerHighest, fontSize: 12)),
                    ),
                  ),
                Expanded(
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: Luxe.brand,
                          ),
                        )
                      : ordered.isEmpty
                      ? Center(
                          child: Text('No products yet.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12, fontWeight: FontWeight.w600)),
                        )
                      : ListView.separated(
                          controller: scrollController,
                          padding: EdgeInsets.fromLTRB(
                            BaseSpacing.lg,
                            0,
                            BaseSpacing.lg,
                            BaseSpacing.lg,
                          ),
                          itemCount: ordered.length,
                          separatorBuilder: (_, __) =>
                              SizedBox(height: BaseSpacing.xs),
                          itemBuilder: (_, i) {
                            final product = ordered[i];
                            final id = product['productId'] as String? ?? '';
                            final isSelected = _selected.contains(id);
                            final selectedIndex = isSelected
                                ? _selected.indexOf(id)
                                : -1;
                            return _ProductRow(
                              name: product['name'] as String? ?? 'Product',
                              image: product['image'] as String?,
                              price: (product['price'] as num?)?.toDouble(),
                              isSelected: isSelected,
                              onToggle: () => _toggle(id),
                              onMoveUp: isSelected && selectedIndex > 0
                                  ? () => _moveUp(selectedIndex)
                                  : null,
                              onMoveDown:
                                  isSelected &&
                                      selectedIndex < _selected.length - 1
                                  ? () => _moveDown(selectedIndex)
                                  : null,
                            );
                          },
                        ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    BaseSpacing.lg,
                    BaseSpacing.xs,
                    BaseSpacing.lg,
                    BaseSpacing.lg,
                  ),
                  child: GestureDetector(
                    onTap: _isSaving ? null : _save,
                    child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(minHeight: 50),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Luxe.brand,
                        borderRadius: BorderRadius.circular(BaseRadius.md),
                      ),
                      child: _isSaving
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Theme.of(context).colorScheme.surface,
                              ),
                            )
                          : Text('Save', style: TextStyle(color: Theme.of(context).colorScheme.surface, fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProductRow extends StatelessWidget {
  final String name;
  final String? image;
  final double? price;
  final bool isSelected;
  final VoidCallback onToggle;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;

  const _ProductRow({
    required this.name,
    required this.image,
    required this.price,
    required this.isSelected,
    required this.onToggle,
    this.onMoveUp,
    this.onMoveDown,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: BaseSpacing.sm,
        vertical: BaseSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: isSelected
            ? Luxe.brand.withOpacity(0.06)
            : Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(BaseRadius.md),
      ),
      child: Row(
        children: [
          Checkbox(
            value: isSelected,
            onChanged: (_) => onToggle(),
            activeColor: Luxe.brand,
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(BaseRadius.sm),
            child: CommonImageView(
              url: image,
              height: 40,
              width: 40,
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(width: BaseSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, overflow: TextOverflow.ellipsis, maxLines: 1, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12, fontWeight: FontWeight.w600)),
                if (price != null)
                  Text(StoreCurrency.format(price), style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 10.5, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          if (isSelected) ...[
            GestureDetector(
              onTap: onMoveUp,
              child: Icon(
                Icons.keyboard_arrow_up_rounded,
                size: 22,
                color: onMoveUp != null
                    ? Theme.of(context).colorScheme.onSurface
                    : Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
            ),
            GestureDetector(
              onTap: onMoveDown,
              child: Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 22,
                color: onMoveDown != null
                    ? Theme.of(context).colorScheme.onSurface
                    : Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
