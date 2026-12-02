import 'package:book_store_app/app/components/auth_or_row.dart';
import 'package:book_store_app/app/components/social_sign_in_row.dart';
import 'package:book_store_app/app/modules/auth/controller/auth_controller.dart';
import 'package:book_store_app/app/modules/login/controller/auth_tabs_controller.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Login form (dark Luxe). Embedded in `AuthTabsView`, which owns the scroll
/// view, so this is a plain column.
class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  // The form's controllers belong to this screen: created here, disposed with it.
  late final TextEditingController _email;
  late final TextEditingController _password;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final AuthController authController = AuthController.to;

  @override
  void initState() {
    super.initState();
    _email = TextEditingController();
    _password = TextEditingController();
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    authController.login(email: _email.text, password: _password.text);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(() => authController.sellerIntent.value
            ? const Padding(padding: EdgeInsets.only(bottom: 12), child: LuxeBadge('Seller login', tone: LuxeTone.gold, icon: Icons.storefront_outlined, dark: true))
            : const SizedBox.shrink()),
        Form(
          key: _formKey,
          child: Column(
            children: [
              LuxeRise(
                order: 3,
                child: LuxeField(
                  dark: true,
                  label: 'Phone or email'.tr,
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.username],
                  validator: authController.validateEmail,
                ),
              ),
              const SizedBox(height: 14),
              LuxeRise(
                order: 4,
                child: Obx(
                  () => LuxeField(
                    dark: true,
                    label: 'Password'.tr,
                    controller: _password,
                    obscure: !authController.isPasswordVisible.value,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    validator: authController.validatePassword,
                    suffix: IconButton(
                      tooltip: (authController.isPasswordVisible.value ? 'Hide password' : 'Show password').tr,
                      onPressed: authController.togglePasswordVisibility,
                      icon: Icon(
                        authController.isPasswordVisible.value ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        color: Luxe.mutedOnDark,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(44, 44), foregroundColor: Luxe.goldLight),
            onPressed: () => Get.toNamed(Routes.forgetPasswordView),
            child: Text('Forgot password?'.tr, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(height: 4),
        LuxeRise(
          order: 4,
          child: Obx(
            () => LuxeButton(
              label: (authController.isLoading.value ? 'Signing In…' : 'Log in').tr,
              trailing: Icons.chevron_right_rounded,
              loading: authController.isLoading.value,
              onPressed: authController.isLoading.value ? null : _submit,
            ),
          ),
        ),
        Obx(() => authController.sellerLoginHint.value
            ? Padding(
                padding: const EdgeInsets.only(top: 14),
                child: GlassCard(
                  dark: true,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Selling on Edudeen? Seller accounts sign in with the Seller login.'.tr, style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.4)),
                    const SizedBox(height: 8),
                    TextButton(
                      key: const Key('useSellerLogin'),
                      style: TextButton.styleFrom(minimumSize: const Size(44, 44), foregroundColor: Luxe.goldLight, padding: EdgeInsets.zero),
                      onPressed: authController.useSellerLogin,
                      child: Text('Use Seller login'.tr, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ]),
                ),
              )
            : const SizedBox.shrink()),
        const SizedBox(height: 26),
        LuxeRise(order: 4, child: const AuthOrRow(label: 'or continue with', dark: true)),
        const SizedBox(height: 18),
        LuxeRise(
          order: 4,
          child: Obx(
            () => SocialSignInRow(
              dark: true,
              onGoogle: authController.signInWithGoogle,
              onApple: authController.signInWithApple,
              isBusy: authController.isSocialLoading.value,
              activeProvider: authController.activeSocialProvider.value,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Center(
          child: TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
            onPressed: () => Get.find<AuthTabsController>().switchTab(1),
            child: Text.rich(
              TextSpan(
                text: '${'New here?'.tr} ',
                style: const TextStyle(color: Luxe.mutedOnDark),
                children: [
                  TextSpan(text: 'Create account'.tr, style: const TextStyle(color: Luxe.goldLight, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
