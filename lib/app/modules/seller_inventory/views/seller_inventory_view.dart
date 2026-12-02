import 'package:book_store_app/app/data/repositories/seller_inventory_repository.dart';
import 'package:book_store_app/app/modules/seller/widgets/screen_states.dart';
import 'package:book_store_app/app/modules/seller/widgets/seller_sheet.dart';
import 'package:book_store_app/app/modules/seller_inventory/controllers/seller_inventory_controller.dart';
import 'package:book_store_app/app/modules/seller_products/controllers/seller_products_controller.dart';
import 'package:book_store_app/app/modules/seller_products/widgets/product_list_actions.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Inventory (physical products). English, seller panel.
class SellerInventoryView extends GetView<SellerInventoryController> {
  const SellerInventoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() => PopScope(
          canPop: !controller.dirty,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            final leave = await _confirm('Discard changes?', 'Your stock changes are not saved.', 'Discard');
            if (leave) {
              controller.discard();
              Get.back();
            }
          },
          child: Scaffold(
            appBar: const CustomAppBarTwo(title: 'Inventory'),
            body: _body(context),
            bottomNavigationBar: _bottomBar(context),
          ),
        ));
  }

  Widget _body(BuildContext context) {
    final firstLoad = controller.isLoading.value && controller.products.isEmpty && controller.query.value.isEmpty;
    if (firstLoad) return const ListSkeleton();
    if (controller.failed.value && controller.products.isEmpty && controller.query.value.isEmpty) {
      return ErrorRetry(message: 'Could not load your inventory.', onRetry: controller.load);
    }
    final s = controller.stats.value;
    // The search box stays on screen while a search reloads the list.
    final searching = controller.isLoading.value;
    return RefreshIndicator(
      color: Luxe.goldDeep,
      onRefresh: controller.load,
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.extentAfter < 300) controller.loadMore();
          return false;
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Column(children: [
                IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Expanded(child: SellerStatCard(label: 'In stock', count: s.inStock, icon: Icons.inventory_2_outlined)),
                    const SizedBox(width: 10),
                    Expanded(child: SellerStatCard(label: 'Low', count: s.lowStock, icon: Icons.warning_amber_rounded)),
                  ]),
                ),
                const SizedBox(height: 10),
                IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Expanded(child: SellerStatCard(label: 'Out', count: s.outOfStock, icon: Icons.remove_shopping_cart_outlined)),
                    const SizedBox(width: 10),
                    Expanded(child: SellerStatCard(label: 'Unlimited', count: s.unlimited, icon: Icons.all_inclusive_rounded)),
                  ]),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: _InventorySearch(controller: controller),
            ),
            if (searching)
              const SizedBox(height: 260, child: ListSkeleton(rows: 3, rowHeight: 72))
            else if (controller.failed.value)
              SizedBox(height: 260, child: ErrorRetry(message: 'Could not load your inventory.', onRetry: controller.load))
            else if (controller.products.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: controller.query.value.isNotEmpty
                    ? const EmptyMessage(icon: Icons.search_off_rounded, title: 'No products match your search', body: 'Try a different keyword')
                    : const EmptyMessage(
                        icon: Icons.inventory_2_outlined,
                        title: 'No physical products',
                        body: 'Stock is tracked for physical products. Digital products have no stock.',
                      ),
              )
            else
              for (final p in controller.products) _Row(product: p, controller: controller),
            if (controller.isLoadingMore.value)
              const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator(color: Luxe.goldDeep))),
          ],
        ),
      ),
    );
  }

  Widget? _bottomBar(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final decoration = BoxDecoration(color: cs.surface, border: Border(top: BorderSide(color: cs.outlineVariant.withValues(alpha: .7))));
    if (controller.selectedIds.isNotEmpty) {
      return Container(
        decoration: decoration,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
            child: Row(children: [
              Semantics(
                button: true,
                label: 'Clear selection',
                child: GestureDetector(
                  onTap: controller.selectedIds.clear,
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(width: 48, height: 48, child: Icon(Icons.close_rounded, color: cs.onSurface)),
                ),
              ),
              Expanded(child: Text('${controller.selectedIds.length} selected', style: const TextStyle(fontWeight: FontWeight.w600))),
              for (final m in BulkStockMode.values) ...[
                LuxeButton(
                  key: Key('bulk_${m.name}'),
                  label: switch (m) { BulkStockMode.set => 'Set', BulkStockMode.add => 'Add', BulkStockMode.subtract => 'Subtract' },
                  expand: false,
                  height: 44,
                  style: m == BulkStockMode.set ? LuxeButtonStyle.ink : LuxeButtonStyle.ghost,
                  onPressed: controller.saving.value ? null : () => _bulk(m),
                ),
                const SizedBox(width: 6),
              ],
            ]),
          ),
        ),
      );
    }
    if (!controller.dirty) return null;
    return Container(
      decoration: decoration,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(children: [
            Expanded(child: Text('${controller.pending.length} unsaved change${controller.pending.length == 1 ? '' : 's'}', style: const TextStyle(fontWeight: FontWeight.w600))),
            LuxeButton(label: 'Discard', expand: false, height: 48, style: LuxeButtonStyle.ghost, onPressed: controller.saving.value ? null : controller.discard),
            const SizedBox(width: 8),
            LuxeButton(key: const Key('saveStock'), label: 'Save', expand: false, height: 48, loading: controller.saving.value, onPressed: controller.saving.value ? null : _save),
          ]),
        ),
      ),
    );
  }

  Future<void> _save() async {
    final zero = controller.pendingZero;
    if (zero.isNotEmpty) {
      final ok = await _confirm('Set stock to 0?',
          '${zero.map((p) => p.name).join(', ')} will show as out of stock.', 'Set to 0');
      if (!ok) return;
    }
    final skipped = await controller.save();
    if (skipped.isNotEmpty) await showSkipped(skipped);
  }

  Future<void> _bulk(BulkStockMode m) async {
    final value = await showSellerSheet<int>(
      _NumberSheet(
        title: switch (m) {
          BulkStockMode.set => 'Set stock to',
          BulkStockMode.add => 'Add to stock',
          BulkStockMode.subtract => 'Subtract from stock',
        },
        label: 'Quantity (0 to 100,000)',
        validate: SellerInventoryController.validateBulkValue,
      ),
    );
    if (value == null) return;
    if (m == BulkStockMode.set && value == 0) {
      final ok = await _confirm('Set stock to 0?', 'The selected products will show as out of stock.', 'Set to 0');
      if (!ok) return;
    }
    final skipped = await controller.bulk(m, value);
    if (skipped.isNotEmpty) await showSkipped(skipped);
  }
}

/// Search box that owns its text (and keeps it while the list reloads).
class _InventorySearch extends StatefulWidget {
  const _InventorySearch({required this.controller});
  final SellerInventoryController controller;

  @override
  State<_InventorySearch> createState() => _InventorySearchState();
}

class _InventorySearchState extends State<_InventorySearch> {
  late final TextEditingController _c = TextEditingController(text: widget.controller.query.value);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SellerSearchField(
        key: const Key('inventorySearch'),
        controller: _c,
        hint: 'Search products',
        onChanged: widget.controller.onSearch,
      );
}

Future<bool> _confirm(String title, String body, String action) async =>
    await Get.dialog<bool>(AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(title, style: const TextStyle(fontFamily: Luxe.serif, fontWeight: FontWeight.w600)),
      content: Text(body),
      actions: [
        LuxeButton(label: 'Cancel', expand: false, height: 44, style: LuxeButtonStyle.ghost, onPressed: () => Get.back(result: false)),
        LuxeButton(label: action, expand: false, height: 44, onPressed: () => Get.back(result: true)),
      ],
    )) ??
    false;

class _Row extends StatelessWidget {
  const _Row({required this.product, required this.controller});
  final SellerProduct product;
  final SellerInventoryController controller;

  @override
  Widget build(BuildContext context) {
    final p = product;
    final cs = Theme.of(context).colorScheme;
    final editable = SellerInventoryController.editable(p);
    return Obx(() {
      final selected = controller.selectedIds.contains(p.id);
      final changed = controller.pending.containsKey(p.id);
      final stock = controller.shownStock(p);
      final low = p.stock != null && stock <= p.lowStockThreshold;
      final note = [
        'Low-stock limit ${p.lowStockThreshold}${p.hasCustomThreshold ? '' : ' (default)'}',
        if (!editable && p.variantCount > 1) '${p.variantCount} variants – edit in the product',
      ].join(' · ');
      return Padding(
        key: Key('inv_${p.id}'),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: GestureDetector(
          onLongPress: () => controller.toggleSelect(p.id),
          onTap: controller.selectedIds.isNotEmpty ? () => controller.toggleSelect(p.id) : null,
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: selected ? Luxe.gold : cs.outlineVariant.withValues(alpha: .7), width: selected ? 2 : 1),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface)),
                    const SizedBox(height: 6),
                    Wrap(spacing: 6, runSpacing: 6, children: [
                      if (p.stock == null) const LuxeBadge('Unlimited', tone: LuxeTone.muted) else if (stock == 0) const LuxeBadge('Out of stock', tone: LuxeTone.bad) else if (low) const LuxeBadge('Low stock', tone: LuxeTone.warn),
                      if (changed) const LuxeBadge('Unsaved', tone: LuxeTone.gold),
                    ]),
                    const SizedBox(height: 6),
                    Text(note, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                  ]),
                ),
              ),
              if (editable) ...[
                _Step(key: Key('minus_${p.id}'), icon: Icons.remove_rounded, label: 'Less', onTap: stock > 0 ? () => controller.bump(p, -1) : null),
                GestureDetector(
                  onTap: () => _typeStock(p),
                  behavior: HitTestBehavior.opaque,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                    child: Center(
                      child: Text('$stock',
                          key: Key('stock_${p.id}'),
                          style: TextStyle(fontFamily: Luxe.serif, fontSize: 18, fontWeight: FontWeight.w700, color: changed ? Luxe.goldDeep : cs.onSurface)),
                    ),
                  ),
                ),
                _Step(key: Key('plus_${p.id}'), icon: Icons.add_rounded, label: 'More', onTap: () => controller.bump(p, 1)),
              ] else
                Padding(padding: const EdgeInsets.only(top: 12, right: 6), child: Text(p.stockLabel, style: const TextStyle(fontWeight: FontWeight.w700))),
              PopupMenuButton<String>(
                key: Key('invMenu_${p.id}'),
                tooltip: 'More',
                style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                onSelected: (v) => v == 'limit' ? _limit(p) : _history(p),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'limit', child: Text('Low-stock limit')),
                  PopupMenuItem(value: 'history', child: Text('Stock history')),
                ],
              ),
            ]),
          ),
        ),
      );
    });
  }

  Future<void> _typeStock(SellerProduct p) async {
    final v = await showSellerSheet<int>(
      _NumberSheet(
        title: 'Stock',
        label: 'Stock',
        initial: '${controller.shownStock(p)}',
        validate: SellerProductsController.validateStock,
      ),
    );
    if (v != null) controller.setPending(p, v);
  }

  Future<void> _limit(SellerProduct p) async {
    final v = await showSellerSheet<int>(
      _NumberSheet(
        title: 'Low-stock limit',
        label: 'Warn me at (0 to 1000, default 10)',
        initial: '${p.lowStockThreshold}',
        validate: SellerInventoryController.validateThreshold,
        resetLabel: p.hasCustomThreshold ? 'Use default' : null,
      ),
    );
    if (v == null) return;
    await controller.setThreshold(p, v < 0 ? null : v);
  }

  Future<void> _history(SellerProduct p) =>
      showSellerSheet(_HistorySheet(product: p, load: () => controller.history(p)));
}

/// 44 px round stepper button.
class _Step extends StatelessWidget {
  const _Step({super.key, required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(shape: BoxShape.circle, color: onTap == null ? cs.surfaceContainerHighest : Luxe.gold.withValues(alpha: .18)),
              child: Icon(icon, size: 20, color: onTap == null ? cs.outline : Luxe.goldDeep),
            ),
          ),
        ),
      ),
    );
  }
}

/// Validated whole-number entry. Returns the number, or -1 for [resetLabel].
class _NumberSheet extends StatefulWidget {
  const _NumberSheet({required this.title, required this.label, required this.validate, this.initial = '', this.resetLabel});
  final String title, label, initial;
  final String? resetLabel;
  final String? Function(String) validate;

  @override
  State<_NumberSheet> createState() => _NumberSheetState();
}

class _NumberSheetState extends State<_NumberSheet> {
  late final TextEditingController _c = TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _submit() {
    final err = widget.validate(_c.text);
    setState(() => _error = err);
    if (err == null) Get.back(result: int.parse(_c.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    return SellerSheetFrame(
      title: widget.title,
      children: [
        LuxeField(key: const Key('numberField'), label: widget.label, controller: _c, keyboardType: TextInputType.number, errorText: _error),
        const SizedBox(height: 16),
        Row(children: [
          if (widget.resetLabel != null) ...[
            Expanded(child: LuxeButton(label: widget.resetLabel!, style: LuxeButtonStyle.ghost, height: 52, onPressed: () => Get.back(result: -1))),
            const SizedBox(width: 10),
          ],
          Expanded(child: LuxeButton(key: const Key('numberOk'), label: 'OK', height: 52, onPressed: _submit)),
        ]),
      ],
    );
  }
}

class _HistorySheet extends StatefulWidget {
  const _HistorySheet({required this.product, required this.load});
  final SellerProduct product;
  final Future<List<StockHistoryEntry>> Function() load;

  @override
  State<_HistorySheet> createState() => _HistorySheetState();
}

class _HistorySheetState extends State<_HistorySheet> {
  late Future<List<StockHistoryEntry>> _f = widget.load();

  static String sourceLabel(String s) => switch (s) {
        'manual' => 'Edited',
        'bulk' => 'Bulk change',
        'order' => 'Order',
        'return' => 'Return',
        'cancel' || 'cancellation' => 'Cancelled order',
        '' => 'Change',
        _ => s[0].toUpperCase() + s.substring(1).replaceAll('_', ' '),
      };

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('d MMM y, h:mm a');
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.6,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
            child: Text('Stock history', style: TextStyle(fontFamily: Luxe.serif, fontSize: 20, fontWeight: FontWeight.w600, color: cs.onSurface)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text('${widget.product.name} · last 20 changes', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: cs.onSurfaceVariant)),
          ),
          Expanded(
            child: FutureBuilder<List<StockHistoryEntry>>(
              future: _f,
              builder: (_, snap) {
                if (snap.connectionState != ConnectionState.done) return const ListSkeleton(rows: 4, rowHeight: 44);
                if (snap.hasError) {
                  return ErrorRetry(message: 'Could not load the history.', onRetry: () => setState(() => _f = widget.load()));
                }
                final items = snap.data ?? const [];
                if (items.isEmpty) return const EmptyMessage(icon: Icons.history_rounded, title: 'No stock changes yet');
                return ListView(padding: const EdgeInsets.symmetric(horizontal: 8), children: [
                  for (final e in items)
                    ListTile(
                      title: Text('${e.from ?? '–'} → ${e.to ?? '–'}', style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text([sourceLabel(e.source), if (e.at != null) df.format(e.at!.toLocal())].join(' · ')),
                    ),
                ]);
              },
            ),
          ),
        ]),
      ),
    );
  }
}
