import 'package:book_store_app/app/data/models/seo/seo_dashboard_model.dart';
import 'package:book_store_app/app/data/models/seo/seo_meta_model.dart';
import 'package:book_store_app/app/modules/seller/widgets/seller_sheet.dart';
import 'package:book_store_app/app/modules/seller_seo/controllers/seller_seo_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

// ── Completeness overview card ───────────────────────────────────────────────

class SeoCompletenessCard extends StatelessWidget {
  final SeoDashboardModel data;
  const SeoCompletenessCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return LuxeSurface(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('SEO completeness', style: TextStyle(fontFamily: Luxe.serif, fontSize: 16, fontWeight: FontWeight.w600, color: cs.onSurface)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _ScoreStat(label: 'Store', value: data.storeCompleteness)),
            const SizedBox(width: 8),
            Expanded(child: _ScoreStat(label: 'Products avg', value: data.productCompletenessAvg)),
            const SizedBox(width: 8),
            Expanded(child: _ScoreStat(label: 'Checklist', value: data.checklistCompletion)),
          ]),
          const SizedBox(height: 10),
          Text('${data.productCount} product(s) tracked', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _ScoreStat extends StatelessWidget {
  final String label;
  final int value;
  const _ScoreStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tone = value >= 80 ? LuxeTone.ok : (value >= 50 ? LuxeTone.warn : LuxeTone.bad);
    final color = switch (tone) { LuxeTone.ok => const Color(0xFF17A07A), LuxeTone.warn => const Color(0xFFB7791F), _ => cs.error };
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      decoration: BoxDecoration(color: cs.surfaceContainerHighest.withValues(alpha: .5), borderRadius: BorderRadius.circular(16)),
      child: Column(children: [
        Text('$value%', style: TextStyle(fontFamily: Luxe.serif, fontSize: 20, fontWeight: FontWeight.w700, color: color)),
        const SizedBox(height: 2),
        Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
      ]),
    );
  }
}

// ── Checklist card ────────────────────────────────────────────────────────────

class SeoChecklistCard extends StatelessWidget {
  final SellerSeoController controller;
  const SeoChecklistCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return LuxeSurface(
      padding: const EdgeInsets.all(16),
      child: Obx(() {
        final checklist = controller.dashboard.value?.checklist ?? const <SeoChecklistItemModel>[];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('SEO checklist', style: TextStyle(fontFamily: Luxe.serif, fontSize: 16, fontWeight: FontWeight.w600, color: cs.onSurface)),
            const SizedBox(height: 6),
            for (final item in checklist)
              SellerToggleRowCompat(
                item: item,
                busy: controller.isTogglingChecklist.value,
                onToggle: item.automated ? null : (v) => controller.toggleChecklistItem(item.key, v),
              ),
          ],
        );
      }),
    );
  }
}

class SellerToggleRowCompat extends StatelessWidget {
  final SeoChecklistItemModel item;
  final bool busy;
  final ValueChanged<bool>? onToggle;
  const SellerToggleRowCompat({super.key, required this.item, required this.busy, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          Icon(item.done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 22, color: item.done ? const Color(0xFF17A07A) : cs.outline),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(item.label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface)),
                if (item.automated) Text('Automatic', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
              ],
            ),
          ),
          if (onToggle != null) Switch(value: item.done, onChanged: busy ? null : onToggle),
        ],
      ),
    );
  }
}

// ── Store meta card ───────────────────────────────────────────────────────────

class SeoStoreMetaCard extends StatelessWidget {
  final SellerSeoController controller;
  const SeoStoreMetaCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Obx(() {
      final meta = controller.storeMeta.value;
      final hasTitle = meta?.metaTitle?.isNotEmpty ?? false;
      final hasDesc = meta?.metaDescription?.isNotEmpty ?? false;
      return LuxeSurface(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: Text('Store meta', style: TextStyle(fontFamily: Luxe.serif, fontSize: 16, fontWeight: FontWeight.w600, color: cs.onSurface))),
              Semantics(
                button: true,
                label: 'Edit store meta',
                child: GestureDetector(
                  onTap: () => _StoreMetaFormSheet.show(context, controller, existing: meta),
                  behavior: HitTestBehavior.opaque,
                  child: const SizedBox(height: 44, child: Center(child: Text('Edit', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Luxe.goldDeep)))),
                ),
              ),
            ]),
            Text(hasTitle ? meta!.metaTitle! : 'No meta title set', maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: hasTitle ? cs.onSurface : cs.onSurfaceVariant)),
            const SizedBox(height: 4),
            Text(hasDesc ? meta!.metaDescription! : 'No meta description set', maxLines: 3, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, height: 1.4, color: cs.onSurfaceVariant)),
            if (meta?.noindex ?? false) ...[
              const SizedBox(height: 10),
              const LuxeBadge('Hidden from search (noindex)', tone: LuxeTone.bad),
            ],
          ],
        ),
      );
    });
  }
}

class _StoreMetaFormSheet extends StatefulWidget {
  final SellerSeoController controller;
  final SeoMetaModel? existing;
  const _StoreMetaFormSheet({required this.controller, this.existing});

  static void show(BuildContext context, SellerSeoController controller, {SeoMetaModel? existing}) {
    showSellerSheet<void>(_StoreMetaFormSheet(controller: controller, existing: existing));
  }

  @override
  State<_StoreMetaFormSheet> createState() => _StoreMetaFormSheetState();
}

class _StoreMetaFormSheetState extends State<_StoreMetaFormSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _keywordsCtrl;
  late bool _noindex;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleCtrl = TextEditingController(text: e?.metaTitle ?? '');
    _descCtrl = TextEditingController(text: e?.metaDescription ?? '');
    _keywordsCtrl = TextEditingController(text: e?.keywords.join(', ') ?? '');
    _noindex = e?.noindex ?? false;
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
    await widget.controller.saveStoreMeta(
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
      title: 'Edit store meta',
      children: [
        LuxeField(label: 'Meta title', controller: _titleCtrl, maxLength: 70),
        const SizedBox(height: 12),
        LuxeField(label: 'Meta description', controller: _descCtrl, maxLines: 3, maxLength: 320),
        const SizedBox(height: 12),
        LuxeField(label: 'Keywords, comma separated', controller: _keywordsCtrl),
        const SizedBox(height: 12),
        SellerToggleTile(
          icon: Icons.visibility_off_outlined,
          title: 'Hide from search engines',
          subtitle: 'noindex',
          value: _noindex,
          onChanged: () => setState(() => _noindex = !_noindex),
        ),
        const SizedBox(height: 18),
        Obx(() => LuxeButton(label: 'Save changes', height: 52, loading: widget.controller.isSavingStoreMeta.value, onPressed: widget.controller.isSavingStoreMeta.value ? null : _submit)),
      ],
    );
  }
}
