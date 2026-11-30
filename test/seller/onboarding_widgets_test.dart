import 'package:book_store_app/app/modules/seller_onboarding/widgets/onboarding_option_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget c, double scale) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(size: const Size(390, 844), textScaler: TextScaler.linear(scale)),
        child: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: c)),
      ),
    );

void main() {
  for (final scale in [1.0, 1.3]) {
    testWidgets('option card: long text wraps, tap fires, selected state (scale $scale)', (t) async {
      var taps = 0;
      await t.pumpWidget(_host(
        OnboardingOptionCard(
          emoji: '📚',
          title: 'Educator',
          description: 'Worksheets, lesson plans, curriculum and assessments for every level of learner',
          selected: true,
          multi: true,
          onTap: () => taps++,
        ),
        scale,
      ));
      expect(find.byIcon(Icons.check_box_rounded), findsOneWidget);
      await t.tap(find.text('Educator'));
      expect(taps, 1);
      expect(t.getSize(find.byType(OnboardingOptionCard)).height, greaterThanOrEqualTo(44));
      expect(t.takeException(), isNull);
    });
  }
}
