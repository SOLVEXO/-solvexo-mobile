import 'package:book_store_app/app/data/services/network_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Full-screen "no internet" (Luxe): gold tile, serif title, gold retry.
class NoSignalView extends StatelessWidget {
  const NoSignalView({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(color: Luxe.gold.withValues(alpha: .16), borderRadius: BorderRadius.circular(32)),
            child: const Icon(Icons.wifi_off_rounded, size: 44, color: Luxe.goldDeep),
          ),
          const SizedBox(height: 22),
          Text('No Internet'.tr, textAlign: TextAlign.center, style: TextStyle(fontFamily: Luxe.serif, fontSize: 22, fontWeight: FontWeight.w600, color: cs.onSurface)),
          const SizedBox(height: 8),
          Text('Please check your internet connection'.tr, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, height: 1.4, color: cs.onSurfaceVariant)),
          const SizedBox(height: 24),
          LuxeButton(label: 'Try Again'.tr, icon: Icons.refresh_rounded, expand: false, onPressed: () => Get.find<NetworkController>().onInit()),
        ],
      ),
    );
  }
}
