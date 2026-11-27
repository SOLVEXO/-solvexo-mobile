import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget c) => MaterialApp(home: Scaffold(body: SizedBox(width: 200, height: 320, child: c)));

void main() {
  testWidgets('LuxeProductCard shows the cart icon only when an add action is given', (t) async {
    await t.pumpWidget(_wrap(LuxeProductCard(title: 'Paid PDF', priceText: 'Rs 450', onAddToCart: null)));
    expect(find.byIcon(Icons.add_shopping_cart_rounded), findsNothing);
    await t.pumpWidget(_wrap(LuxeProductCard(title: 'Book', priceText: 'Rs 850', onAddToCart: () {})));
    expect(find.byIcon(Icons.add_shopping_cart_rounded), findsOneWidget);
  });
}
