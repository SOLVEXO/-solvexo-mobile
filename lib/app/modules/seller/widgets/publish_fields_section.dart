import 'package:book_store_app/app/modules/seller/utils/publish_rules.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';

/// "Product card style" (book | flat) + "Class range" inputs shared by the
/// Add and Edit product screens. Seller panel: English only.
class PublishFieldsSection extends StatelessWidget {
  const PublishFieldsSection({
    super.key,
    required this.coverStyle,
    required this.classFrom,
    required this.classTo,
    required this.onCoverStyleChanged,
    required this.onClassFromChanged,
    required this.onClassToChanged,
    required this.classRangeRequired,
    this.errorText,
  });

  final String? coverStyle;
  final String? classFrom;
  final String? classTo;
  final ValueChanged<String> onCoverStyleChanged;
  final ValueChanged<String?> onClassFromChanged;
  final ValueChanged<String?> onClassToChanged;

  /// Digital products need a class range to publish.
  final bool classRangeRequired;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fromIdx = PublishRules.classIndex(classFrom);
    final toItems = kClassLevels
        .where((c) => fromIdx < 0 || PublishRules.classIndex(c.slug) >= fromIdx)
        .toList();
    final toValue = toItems.any((c) => c.slug == classTo) ? classTo : null;

    Widget label(String text, {bool required = false, String? hint}) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(TextSpan(
                text: text,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurface),
                children: [if (required) TextSpan(text: ' *', style: TextStyle(color: cs.error))],
              )),
              if (hint != null) Text(hint, style: TextStyle(fontSize: 12, height: 1.4, color: cs.onSurfaceVariant)),
            ],
          ),
        );

    InputDecoration deco(String text) {
      OutlineInputBorder b(Color c, [double w = 1]) => OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: BorderSide(color: c, width: w));
      return InputDecoration(
        labelText: text,
        filled: true,
        fillColor: cs.surface,
        constraints: const BoxConstraints(minHeight: 48),
        border: b(cs.outlineVariant),
        enabledBorder: b(cs.outlineVariant),
        focusedBorder: b(Luxe.gold, 1.6),
        floatingLabelStyle: const TextStyle(color: Luxe.goldDeep, fontWeight: FontWeight.w600),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        label('Product card style', required: true, hint: 'How the product picture looks to buyers. Needed to go live.'),
        Wrap(
          key: const Key('coverStyle'),
          spacing: 8,
          runSpacing: 8,
          children: [
            LuxeChip(label: 'Book cover', icon: Icons.menu_book_rounded, selected: coverStyle == 'book', onTap: () => onCoverStyleChanged('book')),
            LuxeChip(label: 'Flat', icon: Icons.crop_square_rounded, selected: coverStyle == 'flat', onTap: () => onCoverStyleChanged('flat')),
          ],
        ),
        const SizedBox(height: 16),
        label('Class range',
            required: classRangeRequired,
            hint: classRangeRequired ? 'Needed to publish a digital product.' : 'Optional — helps buyers find it by class.'),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                key: const Key('classFrom'),
                initialValue: PublishRules.knownClass(classFrom),
                isExpanded: true,
                decoration: deco('From'),
                items: [for (final c in kClassLevels) DropdownMenuItem(value: c.slug, child: Text(c.label))],
                onChanged: onClassFromChanged,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<String>(
                // Rebuild when "From" changes so the "To" list and value stay valid.
                key: ValueKey('classTo:$classFrom'),
                initialValue: toValue,
                isExpanded: true,
                decoration: deco('To'),
                items: [for (final c in toItems) DropdownMenuItem(value: c.slug, child: Text(c.label))],
                onChanged: onClassToChanged,
              ),
            ),
          ],
        ),
        if (errorText != null) ...[
          const SizedBox(height: 8),
          Text(errorText!, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: cs.error)),
        ],
      ],
    );
  }
}
