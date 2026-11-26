import 'package:book_store_app/config/resources/app_images.dart';
import 'package:book_store_app/config/resources/app_sounds.dart';
import 'package:book_store_app/utils/sound_util.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Top banner (Luxe): ink card, coloured accent icon, serif-free calm text.
class CustomAppSnackbar {
  static void show({
    required String title,
    required String soundPath,
    required String message,
    String imagePath = AppImages.logoImage,
    Color? textColor,
    Color? backgroundColor,
    Color accentColor = Luxe.gold,
    IconData icon = Icons.check_circle_rounded,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    Get.rawSnackbar(
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.transparent,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      padding: EdgeInsets.zero,
      duration: const Duration(seconds: 3),
      isDismissible: true,
      forwardAnimationCurve: Curves.easeOutBack,
      reverseAnimationCurve: Curves.easeIn,
      messageText: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 6, 12),
        decoration: BoxDecoration(
          color: backgroundColor ?? Luxe.ink,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .25), blurRadius: 16, offset: const Offset(0, 6))],
          border: Border.all(color: accentColor.withValues(alpha: .55)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 22, color: accentColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title.tr, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: accentColor)),
                  const SizedBox(height: 2),
                  Text(message, style: TextStyle(fontSize: 12, height: 1.35, color: (textColor ?? Colors.white).withValues(alpha: .85))),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Close'.tr,
              style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
              onPressed: () {
                Get.closeCurrentSnackbar();
                if (onAction != null) onAction();
              },
              icon: Icon(Icons.close_rounded, size: 20, color: (textColor ?? Colors.white).withValues(alpha: .8)),
            ),
          ],
        ),
      ),
    );
    SoundUtil.play(soundPath);
  }

  /// ✅ PRESET TYPES

  static void success(String message) {
    show(
      title: "Success",
      message: message,
      accentColor: const Color(0xFF2E9B6B),
      soundPath: AppSounds.iphoneSuccessSound,
    );
  }

  static void error(String message) {
    show(
      title: "Error",
      message: message,
      icon: Icons.error_outline_rounded,
      accentColor: const Color(0xFFDE4560),
      soundPath: AppSounds.errorSound,
    );
  }

  static void warning(String message) {
    show(
      title: "Warning",
      message: message,
      icon: Icons.warning_amber_rounded,
      accentColor: const Color(0xFFE0A030),
      soundPath: AppSounds.warningSound,
    );
  }
}
