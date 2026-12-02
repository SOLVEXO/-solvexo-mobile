import 'package:book_store_app/config/resources/app_colors.dart';
import 'package:book_store_app/config/resources/app_text_styles.dart';
import 'package:book_store_app/utils/app_font_size.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomText extends StatelessWidget {
  final String text;
  final String fontFamily;
  final Color color;
  final double fontSize;
  final FontWeight fontWeight;
  final TextOverflow? overflow;
  final int? maxLines;
  final FontStyle fontStyle;
  final double? height;
  final double? letterSpacing;
  final TextDecoration? textDecoration;
  final TextDirection? textDirection;
  final TextAlign? textAlign;

  const CustomText({
    super.key,
    required this.text,
    this.color = AppColors.black,
    this.fontSize = AppFontSize.extraSmall,

    this.fontWeight = FontWeight.w400,
    this.overflow,
    this.maxLines,
    this.textAlign,
    this.fontStyle = FontStyle.normal,
    this.height,
    this.letterSpacing,
    this.fontFamily = AppTextStyles.fontFamily,
    this.textDecoration,
    this.textDirection,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text.tr,
      textAlign: textAlign,
      overflow: overflow ?? TextOverflow.visible,
      maxLines: maxLines,
      textDirection: textDirection,

      style: TextStyle(
        color: color,
        // The size is the literal value from the Luxe type scale. It used to go
        // through responsive_sizer's `.sp`, which rendered 14 as 9.5 on a 360x640
        // phone and 12.6 on a Pixel (unreadably small on small devices); the
        // text scale the user chose (up to 1.3) is applied by the app.
        fontSize: fontSize,
        letterSpacing: letterSpacing ?? 0.0,
        fontFamily: fontFamily,
        // Inter has no Urdu glyphs; Urdu text falls back to Nastaliq.
        fontFamilyFallback: const ['NotoNastaliqUrdu'],
        fontWeight: fontWeight,
        fontStyle: fontStyle,
        decoration: textDecoration,
        // height: height,
      ),
    );
  }
}
