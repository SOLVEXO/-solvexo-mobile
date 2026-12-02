import 'package:book_store_app/app/components/svg_icon.dart';
import 'package:book_store_app/config/resources/app_colors.dart';
import 'package:book_store_app/config/resources/app_icons.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomAppBarTwo extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? child;

  /// Foreground colour; null = theme `onSurface`.
  final Color? color;
  final bool centerTitle;
  final bool showBackButton;
  final bool showLeading;

  /// Background; null = the theme scaffold background (ivory in light mode).
  final Color? backgroundColor;
  final Color? iconColor;
  final double appbarHeight;
  final String assetName;
  final List<Widget>? actions;
  final VoidCallback? onBack;

  const CustomAppBarTwo({
    super.key,
    this.title,
    this.color,
    this.centerTitle = false,
    this.showBackButton = true,
    this.showLeading = true,
    this.backgroundColor,
    this.iconColor,
    this.actions,
    this.onBack,
    this.appbarHeight = 64.0,
    this.child,
    this.assetName = AppIcons.home,
  });

  @override
  Size get preferredSize => Size.fromHeight(appbarHeight);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bg = backgroundColor ?? Theme.of(context).scaffoldBackgroundColor;
    final fg = color ?? cs.onSurface;

    Widget glass(Widget icon, String tooltip) => Center(
          child: Semantics(
            button: true,
            label: tooltip,
            excludeSemantics: true,
            child: GestureDetector(
              onTap: onBack ?? () => Get.back(),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: cs.outlineVariant),
                ),
                alignment: Alignment.center,
                child: icon,
              ),
            ),
          ),
        );

    return AppBar(
      foregroundColor: fg,
      backgroundColor: bg,
      centerTitle: centerTitle,
      scrolledUnderElevation: 0,
      elevation: 0,
      toolbarHeight: appbarHeight,
      surfaceTintColor: AppColors.transparent,
      automaticallyImplyLeading: showLeading,
      leadingWidth: 64,
      leading: !showLeading
          ? null
          // arrow_back mirrors in RTL.
          : showBackButton
              ? glass(Icon(Icons.arrow_back_rounded, size: 22, color: fg), 'Back'.tr)
              : glass(SvgIcon(assetName: assetName, size: 22, color: iconColor ?? fg), 'Back'.tr),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            (title ?? '').tr,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontFamily: Luxe.serif, fontSize: 17, height: 1.2, fontWeight: FontWeight.w600, color: fg),
          ),
          if (child != null) child!,
        ],
      ),
      actions: actions,
    );
  }
}
