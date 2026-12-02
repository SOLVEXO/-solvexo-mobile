import 'package:book_store_app/core/design/edudeen_logo.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: Center(child: child)));

void main() {
  testWidgets('EdudeenLogo paints at any progress without errors', (tester) async {
    for (final p in [0.0, .3, .7, 1.0]) {
      await tester.pumpWidget(_host(EdudeenLogo(size: 96, progress: p)));
      expect(find.byType(EdudeenLogo), findsOneWidget);
    }
  });

  testWidgets('LuxeButton calls onPressed and is disabled while loading', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_host(LuxeButton(label: 'Go', onPressed: () => taps++)));
    await tester.tap(find.text('Go'));
    expect(taps, 1);

    await tester.pumpWidget(_host(LuxeButton(label: 'Go', loading: true, onPressed: () => taps++)));
    await tester.tap(find.byType(LuxeButton));
    expect(taps, 1);
  });

  testWidgets('LuxeSegmented reports the tapped index', (tester) async {
    var index = 0;
    await tester.pumpWidget(_host(SizedBox(
      width: 300,
      child: LuxeSegmented(items: const ['Buyer', 'Seller'], index: index, onChanged: (i) => index = i),
    )));
    await tester.tap(find.text('Seller'));
    expect(index, 1);
  });

  testWidgets('LuxeDock selects a tab and shows the cart badge', (tester) async {
    var index = 0;
    await tester.pumpWidget(_host(LuxeDock(
      index: 0,
      onChanged: (i) => index = i,
      items: const [
        LuxeDockItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Home'),
        LuxeDockItem(icon: Icons.shopping_bag_outlined, activeIcon: Icons.shopping_bag, label: 'Cart', badge: 3),
      ],
    )));
    expect(find.text('3'), findsOneWidget);
    await tester.tap(find.text('Cart'));
    expect(index, 1);
  });

  test('Luxe.seg clamps and eases', () {
    expect(Luxe.seg(0, .2, .4), 0);
    expect(Luxe.seg(1, .2, .4), 1);
    expect(Luxe.seg(.3, .2, .4), closeTo(.5, 1e-9));
  });
}
