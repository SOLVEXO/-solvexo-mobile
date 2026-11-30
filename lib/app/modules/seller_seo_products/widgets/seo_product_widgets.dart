import 'package:book_store_app/app/data/models/seo/seo_product_list_item_model.dart';
import 'package:book_store_app/app/modules/seller/widgets/seller_sheet.dart';
import 'package:book_store_app/app/modules/seller_seo_products/controllers/seller_seo_products_controller.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

// ── Product row ──────────────────────────────────────────────────────────────

class SeoProductTile extends StatelessWidget {
  final SeoProductListItemModel product;
  final SellerSeoProductsController controller;
  const SeoProductTile({super.key, required this.product, required this.controller});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final hasTitle = product.seo.metaTitle?.isNotEmpty ?? false;
    final tone = product.completeness >= 80 ? LuxeTone.ok : (product.completeness >= 50 ? LuxeTone.warn : LuxeTone.bad);
    return GestureDetector(
      onTap: () => _ProductSeoFormSheet.show(context, controller, product: product),
      behavior: HitTestBehavior.opaque,
      child: LuxeSurface(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: cs.onSurface)),
                    const SizedBox(height: 2),
                    Text(hasTitle ? product.seo.metaTitle! : 'No meta title set', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: hasTitle ? cs.onSurfaceVariant : const Color(0xFFB7791F))),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              LuxeBadge('${product.completeness}%', tone: tone),
              Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Per-product edit sheet ───────────────────────────────────────────────────

class _ProductSeoFormSheet extends StatefulWidget {
  final SellerSeoProductsController controller;
  final SeoProductListItemModel product;
  const _ProductSeoFormSheet({required this.controller, required this.product});

  static void show(BuildContext context, SellerSeoProductsController controller, {required SeoProductListItemModel product}) {
    showSellerSheet<void>(_ProductSeoFormSheet(controller: controller, product: product));
  }

  @override
  State<_ProductSeoFormSheet> createState() => _ProductSeoFormSheetState();
}

class _ProductSeoFormSheetState extends State<_ProductSeoFormSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _keywordsCtrl;
  late bool _noindex;

  @override
  void initState() {
    super.initState();
    final seo = widget.product.seo;
    _titleCtrl = TextEditingController(text: seo.metaTitle ?? '');
    _descCtrl = TextEditingController(text: seo.metaDescription ?? '');
    _keywordsCtrl = TextEditingController(text: seo.keywords.join(', '));
    _noindex = seo.noindex;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _keywordsCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final keywords = _keywordsCtrl.text.split(',').map((k) => k.trim()).where((k) => k.isNotEmpty).toList();
    await widget.controller.saveProductSeo(
      widget.product.id,
      metaTitle: _titleCtrl.text.trim(),
      metaDescription: _descCtrl.text.trim(),
      keywords: keywords,
      noindex: _noindex,
    );
    if (mounted) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return SellerSheetFrame(
      title: widget.product.name,
      children: [
        LuxeField(label: 'Meta title', controller: _titleCtrl, maxLength: 70),
        const SizedBox(height: 12),
        LuxeField(label: 'Meta description', controller: _descCtrl, maxLines: 3, maxLength: 320),
        const SizedBox(height: 12),
        LuxeField(label: 'Keywords, comma separated', controller: _keywordsCtrl),
        const SizedBox(height: 12),
        SellerToggleTile(icon: Icons.visibility_off_outlined, title: 'Hide from search engines', subtitle: 'noindex', value: _noindex, onChanged: () => setState(() => _noindex = !_noindex)),
        const SizedBox(height: 18),
        Obx(() => LuxeButton(label: 'Save changes', height: 52, loading: widget.controller.isSavingProduct.value, onPressed: widget.controller.isSavingProduct.value ? null : _submit)),
      ],
    );
  }
}

// ── Bulk template sheet ──────────────────────────────────────────────────────

class BulkTemplateFormSheet extends StatefulWidget {
  final SellerSeoProductsController controller;
  const BulkTemplateFormSheet({super.key, required this.controller});

  static void show(BuildContext context, SellerSeoProductsController controller) {
    showSellerSheet<void>(BulkTemplateFormSheet(controller: controller));
  }

  @override
  State<BulkTemplateFormSheet> createState() => _BulkTemplateFormSheetState();
}

class _BulkTemplateFormSheetState extends State<BulkTemplateFormSheet> {
  late final TextEditingController _titleTemplateCtrl;
  late final TextEditingController _descTemplateCtrl;
  bool _onlyMissing = true;

  @override
  void initState() {
    super.initState();
    _titleTemplateCtrl = TextEditingController();
    _descTemplateCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _titleTemplateCtrl.dispose();
    _descTemplateCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_titleTemplateCtrl.text.trim().isEmpty && _descTemplateCtrl.text.trim().isEmpty) return;
    await widget.controller.applyBulkTemplate(
      titleTemplate: _titleTemplateCtrl.text.trim(),
      descriptionTemplate: _descTemplateCtrl.text.trim(),
      onlyMissing: _onlyMissing,
    );
    if (mounted) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return SellerSheetFrame(
      title: 'Bulk apply template',
      subtitle: "Use {{productName}} to insert each product's name.",
      children: [
        LuxeField(label: 'Meta title template', controller: _titleTemplateCtrl),
        const SizedBox(height: 12),
        LuxeField(label: 'Meta description template', controller: _descTemplateCtrl, maxLines: 3),
        const SizedBox(height: 12),
        SellerToggleTile(icon: Icons.filter_alt_outlined, title: 'Only products missing a meta title', value: _onlyMissing, onChanged: () => setState(() => _onlyMissing = !_onlyMissing)),
        const SizedBox(height: 18),
        Obx(() => LuxeButton(label: 'Apply template', height: 52, loading: widget.controller.isApplyingTemplate.value, onPressed: widget.controller.isApplyingTemplate.value ? null : _submit)),
      ],
    );
  }
}
