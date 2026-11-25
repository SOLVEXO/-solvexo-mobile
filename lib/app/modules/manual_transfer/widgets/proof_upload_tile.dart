import 'dart:io';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Bank-proof upload card: a dashed gold drop area when empty; once a file
/// is picked, its thumbnail with a remove button (tap the image to replace).
/// Deliberately rectangular (a receipt, not an avatar).
class ProofUploadTile extends StatelessWidget {
  final File? file;
  final VoidCallback onTap;
  final VoidCallback? onRemove;

  const ProofUploadTile({super.key, required this.file, required this.onTap, this.onRemove});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (file == null) {
      return Semantics(
        button: true,
        label: 'Upload screenshot or receipt'.tr,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: DottedBorderBox(
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 150),
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(gradient: Luxe.goldGradient, shape: BoxShape.circle, boxShadow: Luxe.shadowGold),
                    child: const Icon(Icons.add_a_photo_outlined, color: Luxe.onGold),
                  ),
                  const SizedBox(height: 12),
                  Text('Upload screenshot or receipt'.tr, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w800, color: cs.onSurface)),
                  const SizedBox(height: 2),
                  Text('Tap to take a photo or choose from gallery'.tr, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant)),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Stack(
      children: [
        GestureDetector(
          onTap: onTap,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Image.file(file!, width: double.infinity, height: 200, fit: BoxFit.cover),
          ),
        ),
        if (onRemove != null)
          PositionedDirectional(
            top: 8,
            end: 8,
            child: Semantics(
              button: true,
              label: 'Remove'.tr,
              child: GestureDetector(
                onTap: onRemove,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                    child: const Icon(Icons.close_rounded, size: 18, color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Dashed rounded border (gold), a small standalone painter.
class DottedBorderBox extends StatelessWidget {
  final Widget child;
  const DottedBorderBox({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(22)),
      child: CustomPaint(
        painter: _DashedBorderPainter(color: Luxe.gold.withValues(alpha: .7), radius: 22),
        child: child,
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;
  const _DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius));
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    const dashWidth = 7.0;
    const dashGap = 5.0;
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = distance + dashWidth;
        canvas.drawPath(metric.extractPath(distance, next.clamp(0, metric.length)), paint);
        distance = next + dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) => oldDelegate.color != color || oldDelegate.radius != radius;
}
