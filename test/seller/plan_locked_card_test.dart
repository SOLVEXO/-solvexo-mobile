import 'package:book_store_app/app/modules/seller/widgets/plan_locked_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('with digital purchases off: fixed text, no upgrade button, no server hint', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: PlanLockedCard(title: 'Loyalty is not on your plan', message: 'Upgrade to Pro to unlock this')),
    ));
    expect(find.text("This feature isn't included in your current plan."), findsOneWidget);
    expect(find.textContaining('Upgrade'), findsNothing);
    expect(find.byType(FilledButton), findsNothing);
  });
}
