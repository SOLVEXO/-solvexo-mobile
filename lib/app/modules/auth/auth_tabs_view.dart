import 'package:book_store_app/app/data/services/auth_gate_service.dart';
import 'package:book_store_app/app/modules/login/controller/auth_tabs_controller.dart';
import 'package:book_store_app/app/modules/login/login_view.dart';
import 'package:book_store_app/app/modules/signup/sign_up_view.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Login / Sign up on the Luxe night backdrop. Behaviour is unchanged
/// ([AuthTabsController], the forms and the guest-gate resume logic); only
/// the presentation is new.
class AuthTabsView extends StatelessWidget {
  const AuthTabsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AuthTabsController>();
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        // Backing out of a login/signup that was opened to resume a
        // protected guest action (wishlist, message seller, ...) counts as
        // "declined" — unblock the guard instead of leaving it hanging.
        if (didPop && AuthGateService.instance.isAwaitingResume) {
          AuthGateService.instance.resolveCancelled();
        }
      },
      child: LuxeAuthScaffold(
        title: '',
        titleWidget: Obx(() {
          final login = controller.tabIndex.value == 0;
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Align(
              key: ValueKey(login),
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                (login ? 'Welcome back' : 'Create account').tr,
                style: const TextStyle(fontFamily: Luxe.serif, fontSize: 22, height: 1.15, fontWeight: FontWeight.w600, color: Colors.white),
              ),
            ),
          );
        }),
        subtitleWidget: Obx(() => Text(
              (controller.tabIndex.value == 0 ? 'Sign in to your Edudeen account.' : 'Join thousands of learners and educators.').tr,
              style: const TextStyle(color: Luxe.mutedOnDark, fontSize: 15, height: 1.45),
            )),
        children: [
          LuxeRise(
            order: 2,
            child: Obx(() => LuxeSegmented(
                  dark: true,
                  items: ['Log in'.tr, 'Sign up'.tr],
                  index: controller.tabIndex.value,
                  onChanged: controller.switchTab,
                )),
          ),
          const SizedBox(height: 18),
          Obx(
            () => AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(begin: const Offset(0.04, 0), end: Offset.zero).animate(anim),
                  child: child,
                ),
              ),
              child: controller.tabIndex.value == 0
                  ? const LoginView(key: ValueKey(0))
                  : const SignUpView(key: ValueKey(1)),
            ),
          ),
        ],
      ),
    );
  }
}
