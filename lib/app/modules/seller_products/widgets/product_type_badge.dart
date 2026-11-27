import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';

class ProductTypeBadge extends StatelessWidget {
  final String type;

  const ProductTypeBadge({super.key, required this.type});

  @override
  Widget build(BuildContext context) => LuxeBadge(type, tone: type == 'Digital' ? LuxeTone.blue : LuxeTone.gold);
}
