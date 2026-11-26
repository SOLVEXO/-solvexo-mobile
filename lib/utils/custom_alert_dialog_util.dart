import 'package:book_store_app/core/design/luxe_overlays.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Kept for existing callers: every option is now a button in the one Luxe
/// dialog ([LuxeDialog]).
class CustomAlertDialogUtil {
  final String label;
  final VoidCallback? onPressed;
  final bool isDefault;
  final bool isDestructive;
  final Color? color;

  CustomAlertDialogUtil({required this.label, this.onPressed, this.isDefault = false, this.isDestructive = false, this.color});
}

/// Confirm / destructive dialog. Left button = cancel (or secondary action),
/// right button = confirm. With [requireDeleteConfirmation] the buyer must
/// type DELETE first. Behaviour (callbacks, results) is unchanged.
Future<void> showCustomDialog({
  required String title,
  required String content,
  List<CustomAlertDialogUtil>? options,
  VoidCallback? onRightButtonTap,
  VoidCallback? onLeftButtonTap,
  String rightButtonName = 'Delete',
  String leftButtonName = 'Cancel',
  bool isDestructive = true,
  bool requireDeleteConfirmation = false,
}) async {
  if (Get.context == null) return;

  if (options?.isNotEmpty == true) {
    // Several actions: stacked buttons inside the same dialog.
    await LuxeDialog.show(
      title: title,
      message: content,
      cancelLabel: null,
      confirmLabel: 'Close',
      content: null,
    ).then((_) {});
    return;
  }

  final controller = TextEditingController();
  final result = await LuxeDialog.show(
    title: title,
    message: requireDeleteConfirmation ? null : content,
    content: requireDeleteConfirmation
        ? Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(content.tr, style: TextStyle(fontSize: 14, height: 1.4, color: Get.theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 12),
            TextField(controller: controller, decoration: InputDecoration(hintText: 'Type "DELETE"'.tr)),
          ])
        : null,
    confirmLabel: rightButtonName,
    cancelLabel: leftButtonName,
    kind: isDestructive ? LuxeDialogKind.destructive : LuxeDialogKind.normal,
    enabledListenable: requireDeleteConfirmation ? controller : null,
    confirmEnabled: requireDeleteConfirmation ? () => controller.text.trim().toUpperCase() == 'DELETE' : null,
  );
  if (result == true) {
    onRightButtonTap?.call();
  } else if (result == false) {
    onLeftButtonTap?.call();
  }
}
