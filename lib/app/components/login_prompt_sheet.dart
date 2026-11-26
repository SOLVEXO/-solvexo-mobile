import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_overlays.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Shown by `AuthGateService` whenever a guest taps a protected action
/// (add to wishlist, message a seller, checkout, ...). Not a full navigation
/// redirect — just a nudge with a way in and a way out.
class LoginPromptSheet extends StatelessWidget {
  final String message;
  final VoidCallback onLogin;
  final VoidCallback onSignUp;
  final VoidCallback onClose;

  const LoginPromptSheet({
    super.key,
    required this.message,
    required this.onLogin,
    required this.onSignUp,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return LuxeSheetBody(
      maxHeightFactor: .7,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: IconButton(
              tooltip: 'Close'.tr,
              style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
              onPressed: onClose,
              icon: Icon(Icons.close_rounded, color: cs.onSurfaceVariant),
            ),
          ),
          Center(
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(gradient: Luxe.goldGradient, borderRadius: BorderRadius.circular(22), boxShadow: Luxe.shadowGold),
              child: const Icon(Icons.lock_outline_rounded, color: Luxe.onGold),
            ),
          ),
          const SizedBox(height: 16),
          Text('Login to continue'.tr, textAlign: TextAlign.center, style: TextStyle(fontFamily: Luxe.serif, fontSize: 22, fontWeight: FontWeight.w600, color: cs.onSurface)),
          const SizedBox(height: 6),
          Text(message.tr, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, height: 1.4, color: cs.onSurfaceVariant)),
          const SizedBox(height: 22),
          LuxeButton(label: 'Log In'.tr, onPressed: onLogin),
          const SizedBox(height: 10),
          LuxeButton(label: 'Sign Up'.tr, style: LuxeButtonStyle.ghost, onPressed: onSignUp),
        ],
      ),
    );
  }
}
