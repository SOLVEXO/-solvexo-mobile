import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';

class OrderTypeBadge extends StatelessWidget {
  final String type;

  const OrderTypeBadge({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final isDigital = type == 'Digital';
    return LuxeBadge(type, tone: isDigital ? LuxeTone.blue : LuxeTone.gold, icon: isDigital ? Icons.cloud_download_outlined : Icons.local_shipping_outlined);
  }
}
