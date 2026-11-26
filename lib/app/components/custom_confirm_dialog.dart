import 'package:book_store_app/config/resources/app_colors.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// The app's standard confirm/cancel dialog: a `CustomText` title, either a
/// plain `message` or a custom `content` widget (e.g. a form field), a plain
/// `TextButton` cancel action, and a colored pill confirm action — matching
/// the destructive-action pattern already used across the app (see
/// EditProductDangerZone's delete-product dialog).
///
/// Pops the dialog immediately on confirm, then invokes [onConfirm] — use
/// this for any action whose result is reported via a toast/snackbar rather
/// than an in-dialog loading state.
class CustomConfirmDialog extends StatelessWidget {
  final String title;
  final String? message;
  final Widget? content;
  final String confirmLabel;
  final String cancelLabel;
  final Color confirmColor;
  final VoidCallback? onConfirm;

  const CustomConfirmDialog({
    super.key,
    required this.title,
    this.message,
    this.content,
    this.confirmLabel = 'Confirm',
    this.cancelLabel = 'Cancel',
    this.confirmColor = AppColors.primaryColor,
    this.onConfirm,
  }) : assert(message != null || content != null, 'Provide either message or content');

  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    String? message,
    WidgetBuilder? contentBuilder,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    Color confirmColor = AppColors.primaryColor,
    VoidCallback? onConfirm,
    bool barrierDismissible = true,
  }) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (ctx) => CustomConfirmDialog(
        title: title,
        message: message,
        content: contentBuilder?.call(ctx),
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        confirmColor: confirmColor,
        onConfirm: onConfirm == null
            ? null
            : () {
                Navigator.pop(ctx);
                onConfirm();
              },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    // The old default colour means "normal action" (gold); any other colour
    // (e.g. red) marks a destructive action.
    final danger = confirmColor != AppColors.primaryColor;
    return Dialog(
      backgroundColor: cs.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title.tr, style: TextStyle(fontFamily: Luxe.serif, fontSize: 17, fontWeight: FontWeight.w600, color: cs.onSurface)),
            const SizedBox(height: 10),
            Flexible(
              child: SingleChildScrollView(
                child: content ?? Text(message!.tr, style: TextStyle(fontSize: 14, height: 1.4, color: cs.onSurfaceVariant)),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: LuxeButton(label: cancelLabel.tr, style: LuxeButtonStyle.ghost, height: 46, onPressed: () => Navigator.pop(context))),
                const SizedBox(width: 10),
                Expanded(
                  child: LuxeButton(
                    label: confirmLabel.tr,
                    style: danger ? LuxeButtonStyle.danger : LuxeButtonStyle.gold,
                    height: 46,
                    onPressed: onConfirm,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
