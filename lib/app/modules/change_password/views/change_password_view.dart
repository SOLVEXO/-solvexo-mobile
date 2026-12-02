import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/modules/profile/controllers/profile_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/utils/password_rules.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

// NOTE (architecture): this screen's own `ChangePasswordController` is dead
// code (an empty GetxController) — all real logic lives on the shared
// `ProfileController`, found here rather than owned by this module.
//
/// Change password (Luxe). Pattern: Account hero + LuxeFields with show/hide,
/// a live rules checklist (8–72 characters, differs from the current one,
/// matches the confirmation) and a gold CTA. The server's new token pair is
/// stored by `AuthRepository.changePassword`.
class ChangePasswordView extends StatelessWidget {
  const ChangePasswordView({super.key});

  Widget _eye(RxBool flag) => Obx(() => IconButton(
        tooltip: (flag.value ? 'Hide password' : 'Show password').tr,
        style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
        onPressed: flag.toggle,
        icon: Icon(flag.value ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
      ));

  @override
  Widget build(BuildContext context) {
    // Shared/permanent controller created by the Profile screen: reuse it.
    final c = Get.find<ProfileController>();
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: CustomAppBarTwo(title: 'Change Password'.tr),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 32),
        child: Form(
          key: c.passwordFormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LuxeRise(
                child: LuxeHeroCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(gradient: Luxe.goldGradient, borderRadius: BorderRadius.circular(16)),
                        child: const Icon(Icons.lock_outline_rounded, color: Luxe.onGold),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Keep your account secure'.tr, style: const TextStyle(fontFamily: Luxe.serif, fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white)),
                            const SizedBox(height: 4),
                            Text('Enter your current password, then set a new one.'.tr, style: const TextStyle(fontSize: 12, height: 1.4, color: Luxe.mutedOnDark)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Obx(() => LuxeField(
                    key: const Key('pwCurrent'),
                    label: 'Current Password'.tr,
                    controller: c.currentPasswordController,
                    obscure: !c.showCurrentPassword.value,
                    textInputAction: TextInputAction.next,
                    suffix: _eye(c.showCurrentPassword),
                    validator: (v) => (v == null || v.isEmpty) ? 'Please enter current password'.tr : null,
                  )),
              const SizedBox(height: 12),
              Obx(() => LuxeField(
                    key: const Key('pwNew'),
                    label: 'New Password'.tr,
                    controller: c.newPasswordController,
                    obscure: !c.showNewPassword.value,
                    textInputAction: TextInputAction.next,
                    suffix: _eye(c.showNewPassword),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Please enter new password'.tr;
                      final rule = PasswordRules.validateNew(v);
                      if (rule != null) return rule.tr.replaceAll(r'$minLength', '${PasswordRules.minLength}');
                      if (v == c.currentPasswordController.text) return 'The new password must be different from the current one.'.tr;
                      return null;
                    },
                  )),
              const SizedBox(height: 10),
              _Rules(newCtrl: c.newPasswordController, currentCtrl: c.currentPasswordController, confirmCtrl: c.confirmPasswordController),
              const SizedBox(height: 12),
              Obx(() => LuxeField(
                    key: const Key('pwConfirm'),
                    label: 'Confirm New Password'.tr,
                    controller: c.confirmPasswordController,
                    obscure: !c.showConfirmPassword.value,
                    textInputAction: TextInputAction.done,
                    suffix: _eye(c.showConfirmPassword),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Please confirm password'.tr;
                      if (v != c.newPasswordController.text) return 'Passwords do not match'.tr;
                      return null;
                    },
                  )),
              const SizedBox(height: 24),
              Obx(() => LuxeButton(
                    key: const Key('pwUpdate'),
                    label: (c.isUpdating.value ? 'Updating...' : 'Update Password').tr,
                    onPressed: c.isUpdating.value ? null : c.changePassword,
                  )),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shield_outlined, size: 14, color: cs.onSurfaceVariant),
                  const SizedBox(width: 6),
                  Flexible(child: Text("Choose a strong password you don't use anywhere else.".tr, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Live checklist of the password rules, driven by what is typed.
class _Rules extends StatelessWidget {
  const _Rules({required this.newCtrl, required this.currentCtrl, required this.confirmCtrl});
  final TextEditingController newCtrl;
  final TextEditingController currentCtrl;
  final TextEditingController confirmCtrl;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([newCtrl, currentCtrl, confirmCtrl]),
      builder: (context, _) {
        final v = newCtrl.text;
        final lengthOk = v.length >= PasswordRules.minLength && v.length <= PasswordRules.maxLength;
        final differs = v.isNotEmpty && v != currentCtrl.text;
        final matches = v.isNotEmpty && v == confirmCtrl.text;
        return Container(
          key: const Key('pwRules'),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: .7))),
          child: Column(
            children: [
              _Rule('${PasswordRules.minLength}–${PasswordRules.maxLength} ${'characters'.tr}', lengthOk, v.isNotEmpty),
              _Rule('Different from your current password'.tr, differs, v.isNotEmpty),
              _Rule('Matches the confirmation'.tr, matches, confirmCtrl.text.isNotEmpty),
            ],
          ),
        );
      },
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule(this.text, this.ok, this.started);
  final String text;
  final bool ok;
  final bool started;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = ok ? const Color(0xFF2E9B6B) : (started ? cs.onSurfaceVariant : cs.outline);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        Icon(ok ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: TextStyle(fontSize: 12, color: ok ? cs.onSurface : cs.onSurfaceVariant))),
      ]),
    );
  }
}
