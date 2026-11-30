import 'dart:io';
import 'package:book_store_app/app/components/app_image_picker.dart';
import 'package:book_store_app/app/components/common_image_view.dart';
import 'package:book_store_app/app/data/models/store_banner/store_banner_model.dart';
import 'package:book_store_app/app/modules/seller/widgets/seller_sheet.dart';
import 'package:book_store_app/app/modules/seller_store_banners/controllers/seller_store_banners_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/utils/toast_util.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

const List<String> kBannerTypes = ['hero', 'promotion', 'season', 'collection', 'video'];
/// Backend 5adba44: a slide links to nothing, or to one of the store's own
/// live products / active collections by id. External, category and slug
/// links are refused (400).
const List<String> kBannerLinkTypes = ['none', 'product', 'collection'];
final _hex24 = RegExp(r'^[a-f0-9]{24}$', caseSensitive: false);

/// Create/edit bottom sheet for a store banner — reused for both flows;
/// when [existing] is null this is "Create Banner". Editing is JSON-only
/// server-side (no re-upload), so the image pickers become a read-only
/// preview once a banner already exists.
class StoreBannerFormSheet extends StatefulWidget {
  final SellerStoreBannersController controller;
  final StoreBannerModel? existing;

  const StoreBannerFormSheet({super.key, required this.controller, this.existing});

  static void show(BuildContext context, SellerStoreBannersController controller, {StoreBannerModel? existing}) {
    showSellerSheet<void>(StoreBannerFormSheet(controller: controller, existing: existing));
  }

  @override
  State<StoreBannerFormSheet> createState() => _StoreBannerFormSheetState();
}

class _StoreBannerFormSheetState extends State<StoreBannerFormSheet> {
  late final TextEditingController _ctaLabelCtrl;
  late final TextEditingController _orderCtrl;
  late final TextEditingController _priorityCtrl;

  String _type = 'hero';
  String _linkType = 'none';
  String? _linkTargetId;
  String? _linkTargetName;

  /// An older slide whose link the API no longer accepts (external,
  /// category or a slug): shown so the seller replaces or clears it.
  String? _legacyLink;
  DateTime? _startAt;
  DateTime? _endAt;

  File? _mainFile;

  /// Inline validation message (same rules as the toasts it replaces).
  String? _error;
  File? _mobileFile;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _ctaLabelCtrl = TextEditingController(text: e?.ctaLabel ?? '');
    _orderCtrl = TextEditingController(text: e?.order.toString() ?? '');
    _priorityCtrl = TextEditingController(text: e?.priority.toString() ?? '');
    _type = e?.type ?? 'hero';
    final lt = e?.linkType;
    final target = e?.linkTarget ?? '';
    if ((lt == 'product' || lt == 'collection') && _hex24.hasMatch(target)) {
      _linkType = lt!;
      _linkTargetId = target;
      _linkTargetName = 'Current ${lt == 'product' ? 'product' : 'collection'}';
    } else if (target.isNotEmpty) {
      _legacyLink = '$lt: $target';
    }
    _startAt = e?.startAt;
    _endAt = e?.endAt;
  }

  /// Own live products / active collections only (the API checks it too).
  Future<void> _pickTarget() async {
    final isProduct = _linkType == 'product';
    List<({String id, String name})> items;
    try {
      items = isProduct ? await widget.controller.liveProducts() : await widget.controller.activeCollections();
    } catch (_) {
      ToastUtil.showToast('Could not load your ${isProduct ? 'products' : 'collections'}. Please try again.');
      return;
    }
    if (items.isEmpty) {
      ToastUtil.showToast(isProduct ? 'You have no live products to link to yet.' : 'You have no active collections yet.');
      return;
    }
    final picked = await showSellerSheet<({String id, String name})>(
      SellerSheetFrame(
        title: isProduct ? 'Link to a product' : 'Link to a collection',
        children: [
          for (final i in items) SellerSectionRow(icon: isProduct ? Icons.inventory_2_outlined : Icons.collections_bookmark_outlined, title: i.name, onTap: () => Get.back(result: i)),
        ],
      ),
    );
    if (picked != null) {
      setState(() {
        _linkTargetId = picked.id;
        _linkTargetName = picked.name;
      });
    }
  }

  @override
  void dispose() {
    _ctaLabelCtrl.dispose();
    _orderCtrl.dispose();
    _priorityCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = (isStart ? _startAt : _endAt) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startAt = picked;
      } else {
        _endAt = picked;
      }
    });
  }

  Future<void> _submit() async {
    if (!_isEdit && _mainFile == null) {
      setState(() => _error = 'Choose a banner image');
      return;
    }

    if (_linkType != 'none' && _linkTargetId == null) {
      setState(() => _error = 'Choose the ${_linkType == 'product' ? 'product' : 'collection'} to link to, or pick "None".');
      return;
    }
    // A new slide is active or scheduled, and both take a slot.
    if (!_isEdit && widget.controller.slotsFull) {
      setState(() => _error = 'A store can show at most ${SellerStoreBannersController.maxSlides} banner slides at once. Pause or delete one first.');
      return;
    }
    setState(() => _error = null);
    final ctaLabel = _ctaLabelCtrl.text.trim();
    // '' clears a link on update; on create no target = no link.
    final linkTarget = _linkType == 'none' ? '' : _linkTargetId!;
    final order = int.tryParse(_orderCtrl.text.trim());
    final priority = int.tryParse(_priorityCtrl.text.trim());

    bool ok;
    if (_isEdit) {
      ok = await widget.controller.updateBanner(
        widget.existing!,
        type: _type,
        ctaLabel: ctaLabel.isEmpty ? null : ctaLabel,
        linkType: _linkType == 'none' ? null : _linkType,
        linkTarget: linkTarget,
        order: order,
        priority: priority,
        startAt: _startAt,
        endAt: _endAt,
      );
    } else {
      ok = await widget.controller.createBanner(
        file: _mainFile!,
        mobileFile: _mobileFile,
        type: _type,
        ctaLabel: ctaLabel.isEmpty ? null : ctaLabel,
        linkType: _linkType == 'none' ? 'product' : _linkType,
        linkTarget: linkTarget.isEmpty ? null : linkTarget,
        order: order,
        priority: priority,
        startAt: _startAt,
        endAt: _endAt,
      );
    }
    if (ok && mounted) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 14);
    final cs = Theme.of(context).colorScheme;
    return SellerSheetFrame(
      title: _isEdit ? 'Edit Banner' : 'Create Banner',
      subtitle: _isEdit ? "The image can't be changed after creation — delete and recreate this banner for a new image." : null,
      children: [
        if (_isEdit)
          Row(children: [
            _ImagePreview(url: widget.existing!.imageUrl, label: 'Main'),
            if (widget.existing!.mobileImageUrl != null && widget.existing!.mobileImageUrl!.isNotEmpty) ...[
              const SizedBox(width: 12),
              _ImagePreview(url: widget.existing!.mobileImageUrl, label: 'Mobile'),
            ],
          ])
        else
          Row(children: [
            _ImagePickerSlot(
              label: 'Main Image',
              file: _mainFile,
              onTap: () => AppImagePicker.show(
                title: 'Banner Image',
                maxSide: 2560,
                canRemove: _mainFile != null,
                onPicked: (file) => setState(() {
                  _mainFile = file;
                  _error = null;
                }),
                onRemove: () => setState(() => _mainFile = null),
              ),
            ),
            const SizedBox(width: 12),
            _ImagePickerSlot(
              label: 'Mobile (optional)',
              file: _mobileFile,
              onTap: () => AppImagePicker.show(
                title: 'Mobile Banner Image',
                maxSide: 2560,
                canRemove: _mobileFile != null,
                onPicked: (file) => setState(() => _mobileFile = file),
                onRemove: () => setState(() => _mobileFile = null),
              ),
            ),
          ]),
        gap,
        SellerFormSection(
          title: 'Type',
          child: Wrap(spacing: 8, runSpacing: 8, children: [for (final t in kBannerTypes) LuxeChip(label: t[0].toUpperCase() + t.substring(1), selected: _type == t, onTap: () => setState(() => _type = t))]),
        ),
        gap,
        LuxeField(label: 'CTA Label (optional, e.g. Shop Now)', controller: _ctaLabelCtrl),
        gap,
        SellerFormSection(
          title: 'Links to',
          hint: 'Only your own live product or collection.',
          child: Wrap(spacing: 8, runSpacing: 8, children: [
            for (final t in kBannerLinkTypes)
              LuxeChip(
                label: t == 'none' ? 'None' : t[0].toUpperCase() + t.substring(1),
                selected: _linkType == t,
                onTap: () => setState(() {
                  _linkType = t;
                  _linkTargetId = null;
                  _linkTargetName = null;
                }),
              ),
          ]),
        ),
        if (_legacyLink != null && _linkType == 'none') ...[
          const SizedBox(height: 8),
          Text('Old link ($_legacyLink) is no longer allowed. Saving removes it unless you choose a product or collection.', style: TextStyle(fontSize: 12, color: cs.error)),
        ],
        if (_linkType != 'none') ...[
          const SizedBox(height: 10),
          SellerPickerField(
            key: const Key('pickLinkTarget'),
            text: _linkTargetName ?? '',
            placeholder: 'Choose a ${_linkType == 'product' ? 'live product' : 'collection'}',
            onTap: _pickTarget,
          ),
        ],
        gap,
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: LuxeField(label: 'Order', controller: _orderCtrl, keyboardType: TextInputType.number)),
          const SizedBox(width: 10),
          Expanded(child: LuxeField(label: 'Priority', controller: _priorityCtrl, keyboardType: TextInputType.number)),
        ]),
        gap,
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: _DatePickerField(label: 'Starts', value: _startAt, onTap: () => _pickDate(isStart: true), onClear: () => setState(() => _startAt = null))),
          const SizedBox(width: 10),
          Expanded(child: _DatePickerField(label: 'Ends', value: _endAt, onTap: () => _pickDate(isStart: false), onClear: () => setState(() => _endAt = null))),
        ]),
        if (_error != null) Padding(padding: const EdgeInsets.only(top: 12), child: SellerNoteCard(tone: LuxeTone.bad, icon: Icons.error_outline_rounded, text: _error!)),
        const SizedBox(height: 18),
        Obx(() => LuxeButton(
              label: _isEdit ? 'Save Changes' : 'Create Banner',
              height: 52,
              loading: widget.controller.isSaving.value,
              onPressed: widget.controller.isSaving.value ? null : _submit,
            )),
      ],
    );
  }
}

// ── Image slots ──────────────────────────────────────────────────────────────

class _ImagePickerSlot extends StatelessWidget {
  final String label;
  final File? file;
  final VoidCallback onTap;
  const _ImagePickerSlot({required this.label, required this.file, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
              const SizedBox(height: 6),
              Container(
                height: 90,
                width: double.infinity,
                decoration: BoxDecoration(color: Luxe.gold.withValues(alpha: .08), borderRadius: BorderRadius.circular(16), border: Border.all(color: Luxe.gold.withValues(alpha: .6))),
                child: file != null
                    ? ClipRRect(borderRadius: BorderRadius.circular(15), child: CommonImageView(file: file, fit: BoxFit.cover, height: 90, width: double.infinity))
                    : const Icon(Icons.add_photo_alternate_outlined, color: Luxe.goldDeep, size: 28),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  final String? url;
  final String label;
  const _ImagePreview({required this.url, required this.label});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
          const SizedBox(height: 6),
          ClipRRect(borderRadius: BorderRadius.circular(16), child: CommonImageView(url: url, fit: BoxFit.cover, height: 90, width: double.infinity)),
        ],
      ),
    );
  }
}

// ── Date field ───────────────────────────────────────────────────────────────

class _DatePickerField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final VoidCallback onTap;
  final VoidCallback onClear;
  const _DatePickerField({required this.label, required this.value, required this.onTap, required this.onClear});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(child: SellerPickerField(text: value != null ? DateFormat('MMM d, y').format(value!) : '', placeholder: '—', onTap: onTap)),
          if (value != null)
            Semantics(button: true, label: 'Clear $label', child: GestureDetector(onTap: onClear, behavior: HitTestBehavior.opaque, child: SizedBox(width: 44, height: 48, child: Icon(Icons.close_rounded, size: 18, color: cs.onSurfaceVariant)))),
        ]),
      ],
    );
  }
}
