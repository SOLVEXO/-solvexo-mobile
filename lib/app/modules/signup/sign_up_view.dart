import 'package:book_store_app/app/components/auth_or_row.dart';
import 'package:book_store_app/app/components/common_image_view.dart';
import 'package:book_store_app/app/components/custom_text.dart';
import 'package:book_store_app/app/components/social_sign_in_row.dart';
import 'package:book_store_app/app/components/svg_icon.dart';
import 'package:book_store_app/app/modules/auth/controller/auth_controller.dart';
import 'package:book_store_app/app/modules/login/controller/auth_tabs_controller.dart';
import 'package:book_store_app/config/resources/app_icons.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/core/theme/base_spacing.dart';
import 'package:book_store_app/utils/app_font_size.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SignUpView extends StatefulWidget {
  const SignUpView({super.key});

  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  // The form's controllers belong to this screen: created here, disposed with it.
  late final TextEditingController _first, _last, _email, _phone, _address, _password, _confirm;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final AuthController c = AuthController.to;

  @override
  void initState() {
    super.initState();
    _first = TextEditingController();
    _last = TextEditingController();
    _email = TextEditingController();
    _phone = TextEditingController();
    _address = TextEditingController();
    _password = TextEditingController();
    _confirm = TextEditingController();
  }

  @override
  void dispose() {
    for (final t in [_first, _last, _email, _phone, _address, _password, _confirm]) {
      t.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    c.register(firstName: _first.text, lastName: _last.text, email: _email.text, password: _password.text, phone: _phone.text, address: _address.text);
  }

  @override
  Widget build(BuildContext context) {
    Widget eye(RxBool visible, VoidCallback toggle) => IconButton(
          tooltip: (visible.value ? 'Hide password' : 'Show password').tr,
          onPressed: toggle,
          icon: Icon(visible.value ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Luxe.mutedOnDark, size: 22),
        );

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Profile photo + names ─────────────────────────────────────
          LuxeRise(
            order: 3,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ProfilePhotoPicker(controller: c),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    children: [
                      LuxeField(
                        dark: true,
                        label: 'First name'.tr,
                        controller: _first,
                        textInputAction: TextInputAction.next,
                        validator: c.validateName,
                      ),
                      const SizedBox(height: 12),
                      LuxeField(
                        dark: true,
                        label: 'Last name'.tr,
                        controller: _last,
                        textInputAction: TextInputAction.next,
                        validator: c.validateName,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          LuxeRise(
            order: 4,
            child: Column(
              children: [
                LuxeField(
                  dark: true,
                  label: 'Email address'.tr,
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: c.validateEmail,
                ),
                const SizedBox(height: 12),
                LuxeField(
                  dark: true,
                  label: 'Mobile number'.tr,
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  validator: c.validatePhone,
                ),
                const SizedBox(height: 12),
                LuxeField(
                  dark: true,
                  label: 'Address'.tr,
                  controller: _address,
                  keyboardType: TextInputType.streetAddress,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 12),
                Obx(
                  () => LuxeField(
                    dark: true,
                    label: 'Password'.tr,
                    controller: _password,
                    obscure: !c.isPasswordVisible.value,
                    textInputAction: TextInputAction.next,
                    validator: c.validateNewPassword,
                    suffix: eye(c.isPasswordVisible, c.togglePasswordVisibility),
                  ),
                ),
                const SizedBox(height: 12),
                Obx(
                  () => LuxeField(
                    dark: true,
                    label: 'Confirm password'.tr,
                    controller: _confirm,
                    obscure: !c.isConfirmPasswordVisible.value,
                    textInputAction: TextInputAction.done,
                    validator: (v) => c.validateConfirmPassword(v, _password.text),
                    suffix: eye(c.isConfirmPasswordVisible, c.toggleConfirmPasswordVisibility),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LuxeRise(
            order: 4,
            child: Obx(
              () => LuxeButton(
                label: (c.isLoading.value ? 'Creating Account…' : 'Create Account').tr,
                trailing: Icons.chevron_right_rounded,
                loading: c.isLoading.value,
                onPressed: c.isLoading.value ? null : _submit,
              ),
            ),
          ),
          const SizedBox(height: 26),
          LuxeRise(order: 4, child: const AuthOrRow(label: 'or continue with', dark: true)),
          const SizedBox(height: 18),
          LuxeRise(
            order: 4,
            child: Obx(
              () => SocialSignInRow(
                dark: true,
                onGoogle: c.signInWithGoogle,
                onApple: c.signInWithApple,
                isBusy: c.isSocialLoading.value,
                activeProvider: c.activeSocialProvider.value,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Center(
            child: TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
              onPressed: () => Get.find<AuthTabsController>().switchTab(0),
              child: Text.rich(
                TextSpan(
                  text: '${'Have an account?'.tr} ',
                  style: const TextStyle(color: Luxe.mutedOnDark),
                  children: [TextSpan(text: 'Log in'.tr, style: const TextStyle(color: Luxe.goldLight, fontWeight: FontWeight.w600))],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Profile photo picker — dashed circle + camera badge ─────────────────────

class _ProfilePhotoPicker extends StatelessWidget {
  const _ProfilePhotoPicker({required this.controller});
  final AuthController controller;

  static const double _size = 96;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: controller.pickRegisterProfileImage,
      child: Column(
        children: [
          Obx(() {
            final file = controller.registerProfileImage.value;
            return SizedBox(
              width: _size,
              height: _size,
              child: Stack(
                children: [
                  CustomPaint(
                    size: const Size(_size, _size),
                    painter: const _DashedCirclePainter(color: Color(0x66FFFFFF)),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(4),
                    child: ClipOval(
                      child: file != null
                          ? CommonImageView(
                              file: file,
                              fit: BoxFit.cover,
                              width: _size - 8,
                              height: _size - 8,
                            )
                          : Container(
                              color: const Color(0x14FFFFFF),
                              alignment: Alignment.center,
                              child: SvgIcon(
                                assetName: AppIcons.profileIcon,
                                size: 40,
                                color: Luxe.mutedOnDark,
                              ),
                            ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Luxe.gold,
                        shape: BoxShape.circle,
                        border: Border.all(color: Luxe.midnight, width: 2),
                      ),
                      alignment: Alignment.center,
                      child: controller.isPickingRegisterImage.value
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Luxe.onGold,
                              ),
                            )
                          : const SvgIcon(
                              assetName: AppIcons.uploadImageIcon,
                              size: 15,
                              color: Luxe.onGold,
                            ),
                    ),
                  ),
                ],
              ),
            );
          }),
          SizedBox(height: BaseSpacing.xs),
          CustomText(
            text: 'Add profile photo',
            color: Luxe.goldLight,
            fontSize: AppFontSize.tiny,
            fontWeight: FontWeight.w600,
          ),
        ],
      ),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  final Color color;
  const _DashedCirclePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final radius = size.width / 2;
    final center = Offset(radius, radius);
    const dashCount = 36;
    const dashSweep = 360 / dashCount * 0.6 * (3.1415926535 / 180);
    const gapSweep = 360 / dashCount * 0.4 * (3.1415926535 / 180);
    double angle = 0;
    for (var i = 0; i < dashCount; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - 1),
        angle,
        dashSweep,
        false,
        paint,
      );
      angle += dashSweep + gapSweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedCirclePainter oldDelegate) =>
      oldDelegate.color != color;
}
