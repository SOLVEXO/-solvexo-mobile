import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/new_password_controller.dart';

class NewPasswordView extends StatelessWidget {
  const NewPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ResetPasswordController>();
    Widget eye(RxBool visible, VoidCallback toggle) => IconButton(
          tooltip: (visible.value ? 'Hide password' : 'Show password').tr,
          onPressed: toggle,
          icon: Icon(visible.value ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Luxe.mutedOnDark, size: 22),
        );
    return LuxeAuthScaffold(
      title: 'Reset password'.tr,
      subtitle: 'Set your new Password!'.tr,
      children: [
        LuxeRise(
          order: 2,
          child: Column(
            children: [
              Obx(
                () => LuxeField(
                  dark: true,
                  label: 'Set New Password'.tr,
                  controller: controller.passwordController,
                  obscure: !controller.showPassword.value,
                  textInputAction: TextInputAction.next,
                  suffix: eye(controller.showPassword, controller.togglePassword),
                ),
              ),
              const SizedBox(height: 14),
              Obx(
                () => LuxeField(
                  dark: true,
                  label: 'Confirm password'.tr,
                  controller: controller.confirmPasswordController,
                  obscure: !controller.showConfirmPassword.value,
                  textInputAction: TextInputAction.done,
                  suffix: eye(controller.showConfirmPassword, controller.toggleConfirmPassword),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        LuxeRise(
          order: 3,
          child: Obx(
            () => LuxeButton(
              label: (controller.isLoading.value ? 'Updating...' : 'Reset Password').tr,
              trailing: Icons.chevron_right_rounded,
              loading: controller.isLoading.value,
              onPressed: controller.isLoading.value ? null : controller.resetPassword,
            ),
          ),
        ),
      ],
    );
  }
}
