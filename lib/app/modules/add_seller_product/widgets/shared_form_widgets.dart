import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:book_store_app/app/modules/seller/utils/product_limits.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Label (+ optional hint/required marker) wrapper around a form field —
/// shared by the product-level form and per-variant cards.
class FormFieldSection extends StatelessWidget {
  final String label;
  final String? hint;
  final Widget child;
  final bool required;

  /// Inline validation message under the field (null = none).
  final String? error;

  const FormFieldSection({
    super.key,
    required this.label,
    required this.child,
    this.hint,
    this.required = false,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(children: [
            TextSpan(text: label),
            if (required) TextSpan(text: ' *', style: TextStyle(color: cs.error)),
          ]),
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurface),
        ),
        if (hint != null) ...[
          const SizedBox(height: 2),
          Text(hint!, style: TextStyle(fontSize: 12, height: 1.4, color: cs.onSurfaceVariant)),
        ],
        const SizedBox(height: 8),
        child,
        if (error != null) ...[
          const SizedBox(height: 4),
          Text(error!, style: TextStyle(color: cs.error, fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ],
    );
  }
}

/// Horizontal image picker/thumbnail row — generic over whichever
/// `RxList<String>`/`RxBool` the caller injects, so it can be embedded once
/// at the product level and once per variant card without duplicating logic.
class ImagesSection extends StatelessWidget {
  final String label;
  final String hint;
  final RxList<String> images;
  final RxBool isUploading;
  final VoidCallback onAdd;
  final void Function(int index) onRemove;

  const ImagesSection({
    super.key,
    required this.label,
    required this.hint,
    required this.images,
    required this.isUploading,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return FormFieldSection(
      label: label,
      hint: hint,
      child: Obx(() {
        final imgs = images.toList();
        final uploading = isUploading.value;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ...List.generate(
                  imgs.length,
                  (i) => Padding(
                        padding: const EdgeInsetsDirectional.only(end: 10),
                        child: ImageThumbnail(url: imgs[i], onRemove: () => onRemove(i), isCover: i == 0),
                      )),
              if (uploading)
                const LoadingThumbnail()
              else if (imgs.length < kMaxProductImages)
                AddImageButton(onTap: onAdd),
            ],
          ),
        );
      }),
    );
  }
}

class ImageThumbnail extends StatelessWidget {
  final String url;
  final VoidCallback onRemove;

  /// The first image is the cover buyers see in lists.
  final bool isCover;
  const ImageThumbnail({super.key, required this.url, required this.onRemove, this.isCover = false});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      width: 88,
      height: 88,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: CachedNetworkImage(
                imageUrl: url,
                memCacheWidth: 264,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(color: cs.surfaceContainerHighest, child: const Center(child: CircularProgressIndicator(strokeWidth: 2, color: Luxe.goldDeep))),
                errorWidget: (_, __, ___) => Container(color: cs.surfaceContainerHighest, child: Icon(Icons.broken_image_rounded, color: cs.onSurfaceVariant, size: 28)),
              ),
            ),
          ),
          if (isCover)
            const PositionedDirectional(start: 6, bottom: 6, child: LuxeBadge('Cover', tone: LuxeTone.gold)),
          PositionedDirectional(
            top: 0,
            end: 0,
            child: Semantics(
              button: true,
              label: 'Remove image',
              child: GestureDetector(
                onTap: onRemove,
                behavior: HitTestBehavior.opaque,
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(color: Color(0xFFDE4560), shape: BoxShape.circle),
                        child: const Icon(Icons.close_rounded, size: 14, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LoadingThumbnail extends StatelessWidget {
  const LoadingThumbnail({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: 88,
      height: 88,
      decoration: BoxDecoration(color: cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(16), border: Border.all(color: cs.outlineVariant)),
      child: const Center(child: CircularProgressIndicator(strokeWidth: 2, color: Luxe.goldDeep)),
    );
  }
}

class AddImageButton extends StatelessWidget {
  final VoidCallback onTap;
  const AddImageButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Add image',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(color: Luxe.gold.withValues(alpha: .08), borderRadius: BorderRadius.circular(16), border: Border.all(color: Luxe.gold.withValues(alpha: .6))),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_photo_alternate_outlined, size: 26, color: Luxe.goldDeep),
              SizedBox(height: 4),
              Text('Add', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Luxe.goldDeep)),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Unlimited stock" placeholder badge shown instead of a stock count field.
class UnlimitedStockPlaceholder extends StatelessWidget {
  const UnlimitedStockPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: const Color(0xFF17A07A).withValues(alpha: .1), borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFF17A07A).withValues(alpha: .3))),
      child: const Row(children: [
        Icon(Icons.all_inclusive_rounded, size: 18, color: Color(0xFF17A07A)),
        SizedBox(width: 8),
        Text('Unlimited stock', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF17A07A))),
      ]),
    );
  }
}

/// Generic unlimited-stock checkbox toggle bound to an injected RxBool, so
/// it can be reused for the product-level field and per-variant fields.
class UnlimitedStockToggle extends StatelessWidget {
  final RxBool value;
  const UnlimitedStockToggle({super.key, required this.value});

  @override
  Widget build(BuildContext context) => Obx(() => SellerCheckRow(label: 'Unlimited stock', value: value.value, onChanged: value.toggle));
}
