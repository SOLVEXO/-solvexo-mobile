import 'package:book_store_app/app/components/comp_controllers/toast_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Toast (Luxe): ink pill with a gold accent bar and icon; red for errors.
/// [bgColor]/[textColor] are kept for callers, but the Luxe look wins unless a
/// caller passes a non-default colour.
class CustomToast extends StatelessWidget {
  final String message;
  final String? imagePath;
  final Color? bgColor;
  final Color? textColor;
  final bool error;

  CustomToast({
    super.key,
    required this.message,
    this.imagePath,
    this.bgColor,
    this.textColor,
    this.error = false,
  });

  final controller = Get.put(ToastControllerX());

  @override
  Widget build(BuildContext context) {
    final accent = error ? const Color(0xFFDE4560) : Luxe.gold;
    return FadeTransition(
      opacity: controller.fade,
      child: SlideTransition(
        position: controller.slide,
        child: Material(
          color: Colors.transparent,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 420, minHeight: 48),
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 16, 10),
            decoration: BoxDecoration(
              color: bgColor ?? Luxe.ink,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: accent.withValues(alpha: .55)),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .25), blurRadius: 16, offset: const Offset(0, 6))],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(error ? Icons.error_outline_rounded : Icons.check_circle_rounded, size: 20, color: accent),
                const SizedBox(width: 10),
                Flexible(child: Text(message, style: TextStyle(fontSize: 14, height: 1.3, fontWeight: FontWeight.w500, color: textColor ?? Colors.white))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
