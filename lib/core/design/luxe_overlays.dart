import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Kinds of dialog: [normal] = gold primary action, [destructive] = red action.
enum LuxeDialogKind { normal, destructive }

/// The one dialog every buyer flow uses (confirm / alert / destructive).
/// Pass [onlyOk] for an alert with a single button. Returns true when the
/// primary button was tapped, false for the secondary one, null when dismissed.
class LuxeDialog {
  LuxeDialog._();

  static Future<bool?> show({
    required String title,
    String? message,
    Widget? content,
    IconData? icon,
    String confirmLabel = 'OK',
    String? cancelLabel = 'Cancel',
    LuxeDialogKind kind = LuxeDialogKind.normal,
    bool barrierDismissible = true,
    bool Function()? confirmEnabled,
    Listenable? enabledListenable,
    Key? confirmKey,
    Key? cancelKey,
  }) {
    return Get.dialog<bool>(
      LuxeDialogView(
        title: title,
        message: message,
        content: content,
        icon: icon,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        kind: kind,
        confirmEnabled: confirmEnabled,
        enabledListenable: enabledListenable,
        confirmKey: confirmKey,
        cancelKey: cancelKey,
      ),
      barrierDismissible: barrierDismissible,
    );
  }
}

class LuxeDialogView extends StatelessWidget {
  const LuxeDialogView({
    super.key,
    required this.title,
    this.message,
    this.content,
    this.icon,
    this.confirmLabel = 'OK',
    this.cancelLabel = 'Cancel',
    this.kind = LuxeDialogKind.normal,
    this.confirmEnabled,
    this.enabledListenable,
    this.confirmKey,
    this.cancelKey,
  });

  final Key? confirmKey;
  final Key? cancelKey;
  final String title;
  final String? message;
  final Widget? content;
  final IconData? icon;
  final String confirmLabel;
  final String? cancelLabel;
  final LuxeDialogKind kind;
  final bool Function()? confirmEnabled;
  final Listenable? enabledListenable;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final danger = kind == LuxeDialogKind.destructive;
    final accent = danger ? const Color(0xFFDE4560) : Luxe.goldDeep;
    Widget confirm() => LuxeButton(
          key: confirmKey ?? const Key('dialogConfirm'),
          label: confirmLabel.tr,
          style: danger ? LuxeButtonStyle.danger : LuxeButtonStyle.gold,
          height: 46,
          onPressed: (confirmEnabled?.call() ?? true) ? () => Get.back(result: true) : null,
        );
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
            if (icon != null) ...[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: accent.withValues(alpha: .12), borderRadius: BorderRadius.circular(16)),
                child: Icon(icon, color: accent),
              ),
              const SizedBox(height: 14),
            ],
            Text(title.tr, style: TextStyle(fontFamily: Luxe.serif, fontSize: 17, fontWeight: FontWeight.w600, color: cs.onSurface)),
            if (message != null || content != null) ...[
              const SizedBox(height: 10),
              Flexible(
                child: SingleChildScrollView(
                  child: content ?? Text(message!.tr, style: TextStyle(fontSize: 14, height: 1.4, color: cs.onSurfaceVariant)),
                ),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                if (cancelLabel != null) ...[
                  Expanded(child: LuxeButton(key: cancelKey ?? const Key('dialogCancel'), label: cancelLabel!.tr, style: LuxeButtonStyle.ghost, height: 46, onPressed: () => Get.back(result: false))),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: enabledListenable == null
                      ? confirm()
                      : ListenableBuilder(listenable: enabledListenable!, builder: (_, __) => confirm()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The one bottom-sheet style: handle, serif title, radius 28, theme surface.
class LuxeSheet {
  LuxeSheet._();

  static Future<T?> show<T>({
    String? title,
    required Widget child,
    bool isScrollControlled = true,
    double maxHeightFactor = .85,
  }) {
    return Get.bottomSheet<T>(
      LuxeSheetBody(title: title, maxHeightFactor: maxHeightFactor, child: child),
      isScrollControlled: isScrollControlled,
      backgroundColor: Colors.transparent,
    );
  }
}

class LuxeSheetBody extends StatelessWidget {
  const LuxeSheetBody({super.key, this.title, required this.child, this.maxHeightFactor = .85});

  final String? title;
  final Widget child;
  final double maxHeightFactor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final mq = MediaQuery.of(context);
    return Container(
      constraints: BoxConstraints(maxHeight: mq.size.height * maxHeightFactor),
      decoration: BoxDecoration(color: cs.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(28))),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: cs.outlineVariant, borderRadius: BorderRadius.circular(2)))),
              if (title != null)
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 4),
                  child: Text(title!.tr, style: TextStyle(fontFamily: Luxe.serif, fontSize: 17, fontWeight: FontWeight.w600, color: cs.onSurface)),
                ),
              const SizedBox(height: 10),
              Flexible(child: SingleChildScrollView(padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 16), child: child)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small centred progress dialog (blocks input, no text needed).
class LuxeProgress {
  LuxeProgress._();

  static void show() {
    Get.dialog(
      PopScope(
        canPop: false,
        child: Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(color: Get.theme.colorScheme.surface, borderRadius: BorderRadius.circular(22), boxShadow: Luxe.shadowSoft(false)),
            alignment: Alignment.center,
            child: const SizedBox(width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 2.4, color: Luxe.gold)),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  static void hide() {
    if (Get.isDialogOpen ?? false) Get.back();
  }
}
