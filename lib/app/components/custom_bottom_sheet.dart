import 'package:book_store_app/core/design/luxe_overlays.dart';
import 'package:flutter/material.dart';

/// Existing callers keep this widget; it is now the one Luxe sheet
/// ([LuxeSheetBody]: handle, serif title, radius 28).
class CustomBottomSheet extends StatelessWidget {
  const CustomBottomSheet({super.key, required this.title, required this.widget, this.height});
  final double? height;
  final Widget widget;
  final String title;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final factor = height == null ? .85 : (height! / screenHeight).clamp(.2, .95);
    return LuxeSheetBody(title: title, maxHeightFactor: factor, child: widget);
  }
}
