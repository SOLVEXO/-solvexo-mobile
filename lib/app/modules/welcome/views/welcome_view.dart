import 'package:book_store_app/app/modules/welcome/controllers/welcome_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

// Seller-only landing screen. Reached exclusively via the "Sell on Edudeen"
// entry point (Account tab, or a Home banner) — never shown at first launch.
// Buyers never see a role picker; guest browsing is the default.
class WelcomeView extends StatelessWidget {
  const WelcomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<WelcomeController>();
    return LuxeAuthScaffold(
      title: 'Sell on Edudeen'.tr,
      subtitle: 'Turn your products into a storefront'.tr,
      children: [
        LuxeRise(
          order: 2,
          child: Text(
            'Reach thousands of buyers already shopping on Edudeen.'.tr,
            style: const TextStyle(color: Luxe.mutedOnDark, fontSize: 14, height: 1.5),
          ),
        ),
        const SizedBox(height: 20),
        LuxeRise(
          order: 3,
          child: GlassCard(
            dark: true,
            radius: 26,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Why sell on Edudeen?'.tr,
                    style: const TextStyle(fontFamily: Luxe.serif, fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 16),
                _Perk(
                  icon: Icons.storefront_outlined,
                  title: 'Create a store in minutes'.tr,
                  subtitle: 'Set up your storefront and list products fast'.tr,
                ),
                const SizedBox(height: 14),
                _Perk(
                  icon: Icons.space_dashboard_outlined,
                  title: 'Manage everything in one place'.tr,
                  subtitle: 'Orders, inventory, and analytics on one dashboard'.tr,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        LuxeRise(
          order: 4,
          child: LuxeButton(
            label: 'Get Started'.tr,
            trailing: Icons.chevron_right_rounded,
            onPressed: controller.startSelling,
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: Text(
            'By continuing you agree to our Terms & Privacy Policy'.tr,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Luxe.mutedOnDark, fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class _Perk extends StatelessWidget {
  const _Perk({required this.icon, required this.title, required this.subtitle});

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(gradient: Luxe.goldGradient, borderRadius: BorderRadius.circular(15)),
          child: Icon(icon, color: Luxe.onGold, size: 24),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
              const SizedBox(height: 3),
              Text(subtitle, style: const TextStyle(color: Luxe.mutedOnDark, fontSize: 13, height: 1.4)),
            ],
          ),
        ),
      ],
    );
  }
}
