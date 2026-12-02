import 'package:book_store_app/app/data/repositories/premium_repository.dart';
import 'package:book_store_app/config/app_config.dart';
import 'package:book_store_app/app/modules/profile/controllers/profile_controller.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/shared_prefrences/app_prefrences.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Premium entry on Home. Shown to guests and to buyers who are not Premium
/// (GET /api/premium/me); hidden for active members. No prices or perks are
/// stated here — the Premium screen shows what the server sends.
class PremiumBanner extends StatefulWidget {
  const PremiumBanner({super.key});

  @override
  State<PremiumBanner> createState() => _PremiumBannerState();
}

class _PremiumBannerState extends State<PremiumBanner> {
  bool _member = false;
  Worker? _userWorker;

  @override
  void initState() {
    super.initState();
    _load();
    if (Get.isRegistered<ProfileController>()) {
      _userWorker = ever(Get.find<ProfileController>().user, (_) => _load());
    }
  }

  @override
  void dispose() {
    _userWorker?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      if (!await AppPreferences.isBuyerSession()) {
        if (mounted && _member) setState(() => _member = false);
        return;
      }
      final status = await PremiumRepository().me();
      if (mounted) setState(() => _member = status.isPremium);
    } catch (_) {
      // Unknown status: keep the banner (it only links to the Premium page).
    }
  }

  @override
  Widget build(BuildContext context) {
    // Premium is a digital purchase: hidden while the app does not sell them.
    if (!AppFeatures.digitalPurchases || _member) return const SizedBox.shrink();
    return LuxeRise(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 20, 0),
        child: Semantics(
          button: true,
          label: 'Edudeen Premium'.tr,
          child: GestureDetector(
            onTap: () => Get.toNamed(Routes.premium),
            behavior: HitTestBehavior.opaque,
            child: LuxeHeroCard(
              radius: 24,
              padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(gradient: Luxe.goldGradient, borderRadius: BorderRadius.circular(15), boxShadow: Luxe.shadowGold),
                    child: const Icon(Icons.workspace_premium_rounded, color: Luxe.onGold, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Edudeen Premium'.tr,
                            style: const TextStyle(fontFamily: Luxe.serif, fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white)),
                        const SizedBox(height: 2),
                        Text('Unlock member prices and more'.tr, style: const TextStyle(fontSize: 12, height: 1.35, color: Luxe.mutedOnDark)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: Colors.white),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
