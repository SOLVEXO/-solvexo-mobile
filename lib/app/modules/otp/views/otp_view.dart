import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../controller/otp_controller.dart';

class OtpView extends StatelessWidget {
  const OtpView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<OtpController>();
    final width = MediaQuery.of(context).size.width;
    // 6 boxes + gaps inside the 24 px side padding.
    final boxSize = ((width - 48 - 5 * 10) / controller.otpLength).clamp(40.0, 56.0);

    return LuxeAuthScaffold(
      title: 'OTP Verification'.tr,
      subtitle: "For your security reason, we need to ensure it's really you.".tr,
      children: [
        LuxeRise(
          order: 2,
          // OTP boxes are always laid out left-to-right, even in Urdu RTL:
          // a code is read as digits, not as text.
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Obx(
              () => PinCodeTextField(
                enabled: !controller.isLocked.value,
                appContext: context,
                length: controller.otpLength,
                controller: controller.otpTextController,
                // We own this controller (`OtpController.onClose` disposes it):
                // without this the package disposes it too on the
                // `Get.offAllNamed` right after a successful verify.
                autoDisposeControllers: false,
                autoFocus: true,
                keyboardType: TextInputType.number,
                animationType: AnimationType.fade,
                animationDuration: const Duration(milliseconds: 250),
                errorAnimationController: controller.errorController,
                beforeTextPaste: controller.canPasteText,
                cursorColor: Luxe.gold,
                backgroundColor: Colors.transparent,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                textStyle: const TextStyle(fontFamily: Luxe.serif, fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white),
                pinTheme: PinTheme(
                  shape: PinCodeFieldShape.box,
                  borderRadius: BorderRadius.circular(15),
                  fieldHeight: boxSize + 6,
                  fieldWidth: boxSize,
                  borderWidth: 1.2,
                  activeFillColor: Colors.white.withValues(alpha: .1),
                  inactiveFillColor: Colors.white.withValues(alpha: .06),
                  selectedFillColor: Colors.white.withValues(alpha: .1),
                  activeColor: Luxe.gold,
                  selectedColor: Luxe.gold,
                  inactiveColor: Colors.white.withValues(alpha: .18),
                  errorBorderColor: const Color(0xFFFF9C94),
                ),
                enableActiveFill: true,
                onChanged: controller.onOtpChanged,
                onCompleted: controller.submitOtp,
              ),
            ),
          ),
        ),
        // Inline error ("attempts left" etc. comes from the controller).
        Obx(
          () => AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: controller.errorText.value.isEmpty
                ? const SizedBox(height: 16)
                : Padding(
                    padding: const EdgeInsets.only(top: 10, bottom: 4),
                    child: Text(
                      controller.errorText.value,
                      key: ValueKey(controller.errorText.value),
                      style: const TextStyle(color: Color(0xFFFF9C94), fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 6),
        // Resend + timer
        Center(
          child: Obx(() {
            if (!controller.resendAvailable.value) {
              return Text('${'Resend in'.tr} ${controller.timerSec}s',
                  style: const TextStyle(color: Luxe.mutedOnDark, fontWeight: FontWeight.w600));
            }
            return controller.isResending.value
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Luxe.gold)),
                  )
                : TextButton(
                    style: TextButton.styleFrom(minimumSize: const Size(44, 44), foregroundColor: Luxe.goldLight),
                    onPressed: controller.resendCode,
                    child: Text('Resend OTP'.tr, style: const TextStyle(fontWeight: FontWeight.w800)),
                  );
          }),
        ),
        const SizedBox(height: 18),
        LuxeRise(
          order: 3,
          child: GlassCard(
            dark: true,
            radius: 18,
            child: Text(
              "${'Please enter the 6 digit code we sent to'.tr} ${controller.email}"
              "\n${'This code expires in 5 minutes.'.tr}", // backend OTP_TTL_SECONDS = 5 * 60
              style: const TextStyle(color: Luxe.mutedOnDark, fontSize: 13, height: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 22),
        LuxeRise(
          order: 4,
          child: Obx(
            () => LuxeButton(
              label: (controller.isLoading.value ? 'Verifying...' : 'Verify').tr,
              trailing: Icons.chevron_right_rounded,
              loading: controller.isLoading.value,
              onPressed: controller.isLoading.value || controller.isLocked.value ? null : () => controller.submitOtp(),
            ),
          ),
        ),
      ],
    );
  }
}
