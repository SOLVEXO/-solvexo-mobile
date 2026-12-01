import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:flutter/material.dart';

// Form controls shared by the AI Studio tool screens (Luxe styling).

/// A field label above any form control.
class AiFieldLabel extends StatelessWidget {
  final String text;
  const AiFieldLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurface)),
    );
  }
}

/// Single-select chip row for small enums (tone, campaign goal, enhancement
/// type) — friendlier on mobile than a dropdown for ≤6 options.
class ChoiceChipGroup<T> extends StatelessWidget {
  final List<T> options;
  final T? selected;
  final String Function(T) labelBuilder;
  final ValueChanged<T> onSelected;

  const ChoiceChipGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.labelBuilder,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final option in options)
          LuxeChip(label: labelBuilder(option), selected: option == selected, onTap: () => onSelected(option)),
      ],
    );
  }
}

/// Tappable "picker" field that opens a bottom sheet ([SimplePickerSheet]) —
/// used for the optional product/category pickers on the tool forms. A chosen
/// value can be cleared when [onClear] is given.
class AiPickerTile extends StatelessWidget {
  final String placeholder;
  final String? value;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  const AiPickerTile({super.key, required this.placeholder, this.value, required this.onTap, this.onClear});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(child: SellerPickerField(text: value ?? '', placeholder: placeholder, onTap: onTap)),
        if (value != null && onClear != null)
          Semantics(
            button: true,
            label: 'Clear selection',
            child: GestureDetector(
              onTap: onClear,
              behavior: HitTestBehavior.opaque,
              child: SizedBox(width: 44, height: 44, child: Icon(Icons.close_rounded, size: 20, color: cs.onSurfaceVariant)),
            ),
          ),
      ],
    );
  }
}
