import 'package:book_store_app/app/components/buyer_states.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Kept for existing callers; it is the shared Luxe empty state
/// ([BuyerEmpty]) with an optional gold call-to-action.
class BaseEmptyView extends StatelessWidget {
  final IconData icon;
  final String assetName;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool isIcon;
  const BaseEmptyView({
    super.key,
    this.assetName = '',
    this.title = 'Nothing here yet',
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.isIcon = true,
    this.icon = Icons.hourglass_empty,
  });

  @override
  Widget build(BuildContext context) => BuyerEmpty(
        icon: icon,
        title: title.tr,
        body: subtitle?.tr,
        action: (actionLabel != null && onAction != null) ? LuxeButton(label: actionLabel!.tr, expand: false, height: 46, onPressed: onAction) : null,
      );
}
