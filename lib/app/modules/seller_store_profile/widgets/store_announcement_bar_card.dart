import 'package:book_store_app/app/data/models/store/store_announcement_bar_model.dart';
import 'package:book_store_app/app/modules/seller_store_profile/controllers/seller_store_profile_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Always-visible card (independent of the profile's global isEditing
/// toggle) — message, type, CTA, active switch and an optional scheduling
/// window for the storefront announcement bar, with its own inline Save.
class StoreAnnouncementBarCard extends StatefulWidget {
  final SellerStoreProfileController c;
  const StoreAnnouncementBarCard({super.key, required this.c});

  @override
  State<StoreAnnouncementBarCard> createState() =>
      _StoreAnnouncementBarCardState();
}

class _StoreAnnouncementBarCardState extends State<StoreAnnouncementBarCard> {
  late final TextEditingController _messageCtrl;
  late final TextEditingController _ctaLabelCtrl;
  late final TextEditingController _ctaLinkCtrl;
  late String _type;
  late bool _isActive;
  DateTime? _startAt;
  DateTime? _endAt;

  @override
  void initState() {
    super.initState();
    final bar =
        widget.c.store.value?.announcementBar ??
        const StoreAnnouncementBarModel();
    _messageCtrl = TextEditingController(text: bar.message ?? '');
    _ctaLabelCtrl = TextEditingController(text: bar.ctaLabel ?? '');
    _ctaLinkCtrl = TextEditingController(text: bar.ctaLink ?? '');
    _type = kAnnouncementTypeLabels.containsKey(bar.type) ? bar.type : 'info';
    _isActive = bar.isActive;
    _startAt = bar.startAt;
    _endAt = bar.endAt;
  }

  @override
  void dispose() {
    _messageCtrl.dispose();
    _ctaLabelCtrl.dispose();
    _ctaLinkCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: (isStart ? _startAt : _endAt) ?? DateTime.now(),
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

  Future<void> _save() async {
    final bar = StoreAnnouncementBarModel(
      message: _messageCtrl.text.trim().isEmpty
          ? null
          : _messageCtrl.text.trim(),
      type: _type,
      ctaLabel: _ctaLabelCtrl.text.trim().isEmpty
          ? null
          : _ctaLabelCtrl.text.trim(),
      ctaLink: _ctaLinkCtrl.text.trim().isEmpty
          ? null
          : _ctaLinkCtrl.text.trim(),
      isActive: _isActive,
      startAt: _startAt,
      endAt: _endAt,
    );
    await widget.c.saveAnnouncementBar(bar);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return LuxeSurface(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Announcement bar',
                  style: TextStyle(
                    fontFamily: Luxe.serif,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                ),
              ),
              Semantics(
                label: 'Announcement bar active',
                child: Switch(
                  value: _isActive,
                  onChanged: (v) => setState(() => _isActive = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LuxeField(
            label: 'Message (e.g. Free shipping this week!)',
            controller: _messageCtrl,
            maxLines: 2,
          ),
          const SizedBox(height: 12),
          Text(
            'Type',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final e in kAnnouncementTypeLabels.entries)
                LuxeChip(
                  label: e.value,
                  selected: _type == e.key,
                  onTap: () => setState(() => _type = e.key),
                ),
            ],
          ),
          const SizedBox(height: 12),
          LuxeField(label: 'CTA label (optional)', controller: _ctaLabelCtrl),
          const SizedBox(height: 12),
          LuxeField(
            label: 'CTA link (optional)',
            controller: _ctaLinkCtrl,
            keyboardType: TextInputType.url,
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _DateField(
                  label: 'Starts',
                  value: _startAt,
                  onTap: () => _pickDate(isStart: true),
                  onClear: () => setState(() => _startAt = null),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DateField(
                  label: 'Ends',
                  value: _endAt,
                  onTap: () => _pickDate(isStart: false),
                  onClear: () => setState(() => _endAt = null),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Obx(
            () => LuxeButton(
              label: 'Save announcement bar',
              height: 52,
              loading: widget.c.isSavingAnnouncementBar.value,
              onPressed: widget.c.isSavingAnnouncementBar.value ? null : _save,
            ),
          ),
        ],
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final VoidCallback onTap;
  final VoidCallback onClear;
  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: SellerPickerField(
                text: value != null
                    ? DateFormat('MMM d, y').format(value!)
                    : '',
                placeholder: '—',
                onTap: onTap,
              ),
            ),
            if (value != null)
              Semantics(
                button: true,
                label: 'Clear $label',
                child: GestureDetector(
                  onTap: onClear,
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(
                    width: 44,
                    height: 48,
                    child: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
