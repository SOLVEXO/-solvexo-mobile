import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _dock(double scale, double width) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(size: Size(width, 800), textScaler: TextScaler.linear(scale)),
        child: Scaffold(
          bottomNavigationBar: SizedBox(
            width: width,
            child: LuxeDock(index: 1, onChanged: (_) {}, items: const [
              LuxeDockItem(icon: Icons.dashboard_outlined, label: 'Dashboard'),
              LuxeDockItem(icon: Icons.inbox_outlined, label: 'Orders'),
              LuxeDockItem(icon: Icons.sell_outlined, label: 'Products'),
              LuxeDockItem(icon: Icons.bar_chart_outlined, label: 'Analytics'),
              LuxeDockItem(icon: Icons.person_outline, label: 'More'),
            ]),
          ),
        ),
      ),
    );

void main() {
  test('dock labels follow the text size up to x1.15 and no further', () {
    expect(dockLabelScaler(TextScaler.noScaling).scale(1), 1.0);
    expect(dockLabelScaler(const TextScaler.linear(1.1)).scale(1), closeTo(1.1, 1e-9));
    expect(dockLabelScaler(const TextScaler.linear(1.3)).scale(1), closeTo(1.15, 1e-9));
    expect(dockLabelScaler(const TextScaler.linear(2.0)).scale(1), closeTo(1.15, 1e-9));
  });

  for (final w in [360.0, 402.0]) {
    for (final s in [1.0, 1.3]) {
      testWidgets('seller dock at ${w.toInt()} pt, text x$s: no overflow, full semantics labels', (t) async {
        final sem = t.ensureSemantics();
        await t.binding.setSurfaceSize(Size(w, 800));
        addTearDown(() => t.binding.setSurfaceSize(null));
        await t.pumpWidget(_dock(s, w));
        await t.pump(const Duration(milliseconds: 400));
        expect(t.takeException(), isNull);
        // The label Text is never scaled above x1.15.
        for (final label in ['Dashboard', 'Orders', 'Products', 'Analytics', 'More']) {
          final text = t.widget<Text>(find.text(label));
          expect(text.textScaler!.scale(1), lessThanOrEqualTo(1.15 + 1e-9));
          expect(find.bySemanticsLabel(RegExp(label)), findsWidgets);
        }
        sem.dispose();
      });
    }
  }
}
