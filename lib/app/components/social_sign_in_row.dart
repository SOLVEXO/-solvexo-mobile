import 'package:book_store_app/app/components/custom_text.dart';
import 'package:book_store_app/app/components/svg_icon.dart';
import 'package:book_store_app/config/resources/app_colors.dart';
import 'package:book_store_app/config/resources/app_icons.dart';
import 'package:book_store_app/core/theme/base_spacing.dart';
import 'package:book_store_app/utils/app_font_size.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Social sign-in row — outlined pill buttons with icon + label. Shared by
// LoginView and SignUpView so both tabs of AuthTabsView offer the same
// providers: Google everywhere, plus Sign in with Apple on iOS only (Apple
// requires it whenever Google sign-in is offered).
class SocialSignInRow extends StatelessWidget {
  const SocialSignInRow({
    super.key,
    required this.onGoogle,
    this.onApple,
    required this.isBusy,
    required this.activeProvider,
    this.appleEnabled,
    this.dark = false,
  });
  final VoidCallback onGoogle;
  final VoidCallback? onApple;
  final bool isBusy;
  final String activeProvider;

  /// Overrides the iOS-only check (tests).
  final bool? appleEnabled;

  /// Glass-on-dark variant for the Luxe night auth screens.
  final bool dark;

  bool get _showApple =>
      onApple != null &&
      (appleEnabled ?? defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _SocialButton(
          key: const Key('socialGoogle'),
          icon: AppIcons.googleIcon,
          label: 'Google',
          onTap: onGoogle,
          disabled: isBusy,
          isLoading: activeProvider == 'google',
          dark: dark,
        ),
        if (_showApple) ...[
          SizedBox(width: BaseSpacing.sm),
          _SocialButton(
            key: const Key('socialApple'),
            icon: AppIcons.appleIcon,
            label: 'Apple',
            onTap: onApple!,
            disabled: isBusy,
            isLoading: activeProvider == 'apple',
            dark: dark,
          ),
        ],
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.disabled = false,
    this.isLoading = false,
    this.dark = false,
  });
  final bool dark;
  final String icon;
  final String label;
  final VoidCallback onTap;
  final bool disabled;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: disabled ? null : onTap,
        child: Opacity(
          opacity: disabled && !isLoading ? 0.5 : 1,
          child: Container(
            height: dark ? 52 : 48,
            decoration: BoxDecoration(
              border: Border.all(color: dark ? const Color(0x24FFFFFF) : AppColors.lightGrey2),
              borderRadius: BorderRadius.circular(dark ? 17 : BaseRadius.md),
              color: dark ? const Color(0x12FFFFFF) : AppColors.white,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: isLoading
                  ? [
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(
                            dark ? const Color(0xFFD4AC00) : AppColors.primaryColor,
                          ),
                        ),
                      ),
                    ]
                  : [
                      // The Apple glyph is black; on glass it must read white.
                      SvgIcon(assetName: icon, size: 18, color: dark && icon == AppIcons.appleIcon ? Colors.white : null),
                      SizedBox(width: BaseSpacing.xxs + 1),
                      Flexible(
                        child: CustomText(
                          text: label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          color: dark ? Colors.white : AppColors.black2,
                          fontSize: AppFontSize.tiny,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
            ),
          ),
        ),
      ),
    );
  }
}
