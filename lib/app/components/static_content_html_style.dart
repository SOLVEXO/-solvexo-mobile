import 'package:get/get.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/config/resources/app_text_styles.dart';
import 'package:book_store_app/core/theme/base_spacing.dart';
import 'package:book_store_app/utils/app_font_size.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';

/// Shared styling for static-content screens (About, Privacy Policy, ...)
/// that render a bundled HTML asset — keeps it in the app's own type
/// scale/colors instead of browser defaults.
final Map<String, Style> staticContentHtmlStyle = {
  "body": Style(
    fontFamily: AppTextStyles.fontFamily,
    color: Get.theme.colorScheme.onSurface,
    fontSize: FontSize(AppFontSize.extraSmall),
    margin: Margins.zero,
  ),
  "h1": Style(
    color: Get.theme.colorScheme.onSurface,
    fontSize: FontSize(AppFontSize.veryLarge),
    fontWeight: FontWeight.w600,
    margin: Margins.only(bottom: BaseSpacing.sm),
  ),
  "h2": Style(
    color: Get.theme.colorScheme.onSurface,
    fontSize: FontSize(AppFontSize.regular),
    fontWeight: FontWeight.w600,
    margin: Margins.only(top: BaseSpacing.lg, bottom: BaseSpacing.xs),
  ),
  "p": Style(margin: Margins.only(bottom: BaseSpacing.sm)),
  "ul": Style(margin: Margins.only(bottom: BaseSpacing.sm)),
  "li": Style(margin: Margins.only(bottom: BaseSpacing.xxs)),
  "a": Style(color: Luxe.goldDeep, textDecoration: TextDecoration.none),
  "strong": Style(fontWeight: FontWeight.w600),
  "em": Style(color: Get.theme.colorScheme.onSurfaceVariant),
};
