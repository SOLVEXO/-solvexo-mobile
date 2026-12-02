import 'package:book_store_app/app/modules/add_seller_product/controllers/add_seller_product_controller.dart'
    show ProductPublishMode;
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Shared "when should this product go live" control, used by both the
/// Add Product and Edit Product screens. Three choices (Draft / Schedule /
/// Publish now); Schedule reveals a date & time field.
class ProductPublishModeSelector extends StatelessWidget {
  final ProductPublishMode mode;
  final ValueChanged<ProductPublishMode> onModeChanged;
  final DateTime? scheduledAt;
  final ValueChanged<DateTime> onScheduledAtChanged;

  const ProductPublishModeSelector({
    super.key,
    required this.mode,
    required this.onModeChanged,
    required this.scheduledAt,
    required this.onScheduledAtChanged,
  });

  static const _icon = {
    ProductPublishMode.now: Icons.bolt_rounded,
    ProductPublishMode.scheduled: Icons.schedule_rounded,
    ProductPublishMode.draft: Icons.edit_note_rounded,
  };

  static const _label = {
    ProductPublishMode.now: 'Publish now',
    ProductPublishMode.scheduled: 'Schedule',
    ProductPublishMode.draft: 'Save as draft',
  };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in ProductPublishMode.values)
              LuxeChip(label: _label[m]!, icon: _icon[m], selected: mode == m, onTap: () => onModeChanged(m)),
          ],
        ),
        const SizedBox(height: 12),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: mode == ProductPublishMode.scheduled
              ? _ScheduleField(key: const ValueKey('schedule-field'), value: scheduledAt, onChanged: onScheduledAtChanged)
              : Padding(
                  key: const ValueKey('status-summary'),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    children: [
                      Icon(mode == ProductPublishMode.now ? Icons.visibility_rounded : Icons.visibility_off_rounded, size: 16, color: cs.onSurfaceVariant),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          mode == ProductPublishMode.now ? 'Visible to buyers immediately after publishing' : 'Hidden — only you can see it until you publish',
                          style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

/// The date & time picker card shown when "Schedule" is selected.
class _ScheduleField extends StatelessWidget {
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;

  const _ScheduleField({super.key, required this.value, required this.onChanged});

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final initial = (value != null && value!.isAfter(now)) ? value! : now.add(const Duration(minutes: 30));
    Widget themed(BuildContext ctx, Widget? child) => Theme(
          data: Theme.of(ctx).copyWith(colorScheme: Theme.of(ctx).colorScheme.copyWith(primary: Luxe.brand, onPrimary: Colors.white)),
          child: child!,
        );

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      builder: themed,
    );
    if (pickedDate == null || !context.mounted) return;

    final pickedTime = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(initial), builder: themed);
    if (pickedTime == null) return;

    onChanged(DateTime(pickedDate.year, pickedDate.month, pickedDate.day, pickedTime.hour, pickedTime.minute));
  }

  String _relativeLabel(DateTime dt) {
    final diff = dt.difference(DateTime.now());
    if (diff.isNegative) return 'This time has already passed';
    if (diff.inMinutes < 60) return 'Goes live in ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Goes live in ${diff.inHours} hr';
    return 'Goes live in ${diff.inDays} day${diff.inDays == 1 ? '' : 's'}';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final hasValue = value != null;
    return Semantics(
      button: true,
      label: 'Choose publish date and time',
      child: GestureDetector(
        onTap: () => _pick(context),
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Luxe.gold.withValues(alpha: .08), borderRadius: BorderRadius.circular(18), border: Border.all(color: Luxe.gold.withValues(alpha: .5))),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(color: Luxe.gold.withValues(alpha: .2), borderRadius: BorderRadius.circular(12)),
                alignment: Alignment.center,
                child: const Icon(Icons.event_available_rounded, size: 19, color: Luxe.goldDeep),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(hasValue ? DateFormat('MMM d, y · h:mm a').format(value!) : 'Choose a publish date & time',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: hasValue ? cs.onSurface : cs.onSurfaceVariant)),
                    Text(hasValue ? _relativeLabel(value!) : 'Tap to pick when this goes live', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, size: 20, color: Luxe.goldDeep),
            ],
          ),
        ),
      ),
    );
  }
}
