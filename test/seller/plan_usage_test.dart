import 'package:book_store_app/app/data/models/platform_plans/platform_entitlements_model.dart';
import 'package:book_store_app/app/modules/seller_platform_plans/widgets/platform_plan_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget c, double scale) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(size: const Size(390, 844), textScaler: TextScaler.linear(scale)),
        child: Scaffold(body: SingleChildScrollView(child: Padding(padding: const EdgeInsets.all(16), child: c))),
      ),
    );

PlatformEntitlementsModel _data(int used, int limit) => PlatformEntitlementsModel(
      currentPlanName: 'Pro',
      products: EntitlementUsage(limit: limit, used: used),
      staffAccounts: const EntitlementUsage(limit: -1, used: 2),
      aiCreditsMonthlyAllowance: 50,
      aiCreditsBalance: 38,
      transactionFeeRate: .08,
      prioritySupport: false,
    );

bool _hasColor(WidgetTester t, Color c) => t.widgetList<Container>(find.byType(Container)).any((w) => w.color == c);

void main() {
  for (final scale in [1.0, 1.3]) {
    testWidgets('usage meter: gold, amber at 80%, red at 100% (scale $scale)', (t) async {
      const amber = Color(0xFFE39B2D), red = Color(0xFFDE4560);
      await t.pumpWidget(_host(UsageCard(data: _data(5, 10)), scale));
      expect(_hasColor(t, amber), isFalse);
      expect(_hasColor(t, red), isFalse);
      await t.pumpWidget(_host(UsageCard(data: _data(8, 10)), scale));
      expect(_hasColor(t, amber), isTrue);
      await t.pumpWidget(_host(UsageCard(data: _data(10, 10)), scale));
      expect(_hasColor(t, red), isTrue);
      expect(find.text('38 left'), findsOneWidget);
      expect(find.text('8.0%'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
