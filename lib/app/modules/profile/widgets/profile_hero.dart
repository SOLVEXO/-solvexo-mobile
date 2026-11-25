import 'package:book_store_app/app/components/common_image_view.dart';
import 'package:book_store_app/app/modules/profile/controllers/profile_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Account header: a navy hero card with the buyer's avatar, name, email and
/// a verified mark, or the guest sign-in card.
class ProfileHero extends StatelessWidget {
  final ProfileController controller;
  const ProfileHero({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final user = controller.user.value;
      return Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 0),
        child: LuxeRise(
          child: LuxeHeroCard(
            padding: const EdgeInsets.all(20),
            child: user == null
                ? _GuestHero(onLoginTap: controller.goToLogin)
                : Row(
                    children: [
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(gradient: Luxe.goldGradient, borderRadius: BorderRadius.circular(22), boxShadow: Luxe.shadowGold),
                        clipBehavior: Clip.antiAlias,
                        alignment: Alignment.center,
                        child: user.profileImage != null
                            ? CommonImageView(url: user.profileImage, width: 68, height: 68, fit: BoxFit.cover)
                            : Text(controller.initials, style: const TextStyle(fontFamily: Luxe.serif, fontSize: 26, fontWeight: FontWeight.w800, color: Luxe.onGold)),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: Luxe.serif, fontSize: 24, height: 1.15, fontWeight: FontWeight.w700, color: Colors.white)),
                            const SizedBox(height: 2),
                            Text(user.email, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, color: Luxe.mutedOnDark)),
                            const SizedBox(height: 8),
                            Wrap(spacing: 6, children: [
                              LuxeBadge('Buyer Account'.tr, dark: true),
                              if (user.isEmailVerified == true) LuxeBadge('Verified'.tr, tone: LuxeTone.ok, icon: Icons.verified_rounded, dark: true),
                            ]),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      );
    });
  }
}

class _GuestHero extends StatelessWidget {
  final VoidCallback onLoginTap;
  const _GuestHero({required this.onLoginTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Welcome, Guest'.tr, style: const TextStyle(fontFamily: Luxe.serif, fontSize: 26, fontWeight: FontWeight.w700, color: Colors.white)),
        const SizedBox(height: 4),
        Text('Login to track orders, save your wishlist and more'.tr, style: const TextStyle(fontSize: 13.5, height: 1.4, color: Luxe.mutedOnDark)),
        const SizedBox(height: 16),
        LuxeButton(label: 'Login / Sign Up'.tr, trailing: Icons.chevron_right_rounded, onPressed: onLoginTap),
      ],
    );
  }
}
