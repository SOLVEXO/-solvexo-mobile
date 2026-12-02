import 'package:book_store_app/app/modules/forget_password/controllers/forget_password_controller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgetPasswordView extends StatelessWidget {
  const ForgetPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ForgotPasswordController>();
    return LuxeAuthScaffold(
      title: 'Forgot password'.tr,
      subtitle:
          "Enter your email that exist on your account for reset your password, You will recieve OTP(One Time Password) on this email's inbox!".tr,
      children: [
        LuxeRise(
          order: 2,
          child: LuxeField(
            dark: true,
            label: 'Email address'.tr,
            controller: controller.emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
          ),
        ),
        const SizedBox(height: 18),
        LuxeRise(
          order: 3,
          child: Obx(
            () => LuxeButton(
              label: (controller.isLoading.value ? 'Sending Otp...' : 'Send reset code').tr,
              trailing: Icons.chevron_right_rounded,
              loading: controller.isLoading.value,
              // Never wired while loading: a fast double-tap must not fire twice.
              onPressed: controller.isLoading.value ? null : controller.sendOtp,
            ),
          ),
        ),
      ],
    );
  }
}
