import 'package:book_store_app/app/modules/seller/utils/store_currency.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Price field prefix from the store's baseCurrency ("Rs" for PKR, "$" for
/// USD). Shows nothing until the currency is known.
class StoreCurrencyPrefix extends StatelessWidget {
  const StoreCurrencyPrefix({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Obx(() {
      final symbol = StoreCurrency.symbol;
      if (symbol.isEmpty) return const SizedBox(width: 14);
      return Padding(
        padding: const EdgeInsets.only(left: 16, right: 4),
        child: Text(symbol, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
      );
    });
  }
}
