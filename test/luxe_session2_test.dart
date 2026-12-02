import 'package:book_store_app/app/components/buyer_states.dart';
import 'package:book_store_app/app/components/custom_confirm_dialog.dart';
import 'package:book_store_app/app/modules/contact_us/controllers/contact_us_controller.dart';
import 'package:book_store_app/app/modules/contact_us/views/contact_us_view.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Widget _wrap(Widget child, {TextDirection dir = TextDirection.ltr, double scale = 1}) => GetMaterialApp(
      home: Directionality(
        textDirection: dir,
        child: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: Scaffold(body: child),
        ),
      ),
    );

void main() {
  testWidgets('LuxeExpandCard: answer hidden until tapped, then shown; 44px+ target', (t) async {
    await t.pumpWidget(_wrap(const LuxeExpandCard(title: 'How do I return an item?', body: Text('Open My Orders and tap Return.'))));
    expect(find.text('Open My Orders and tap Return.'), findsNothing);
    expect(t.getSize(find.text('How do I return an item?')).height, greaterThan(0));
    final tapArea = find.ancestor(of: find.text('How do I return an item?'), matching: find.byType(ConstrainedBox)).first;
    expect(t.getSize(tapArea).height, greaterThanOrEqualTo(56));
    await t.tap(find.text('How do I return an item?'));
    await t.pumpAndSettle();
    expect(find.text('Open My Orders and tap Return.'), findsOneWidget);
    await t.tap(find.text('How do I return an item?'));
    await t.pumpAndSettle();
    expect(find.text('Open My Orders and tap Return.'), findsNothing);
  });

  testWidgets('LuxeExpandCard: no overflow at text scale 1.3 in RTL', (t) async {
    await t.pumpWidget(_wrap(const LuxeExpandCard(title: 'ایک بہت لمبا سوال جو دو لائنوں میں آ سکتا ہے اور بڑے ٹیکسٹ پر بھی ٹھیک رہنا چاہیے', body: Text('جواب'), initiallyExpanded: true), dir: TextDirection.rtl, scale: 1.3));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });

  testWidgets('LuxeEdgeFade wraps a scroller without clipping its content', (t) async {
    await t.pumpWidget(_wrap(SizedBox(
      height: 48,
      child: LuxeEdgeFade(
        child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsetsDirectional.only(end: 36), children: const [Chip(label: Text('All')), Chip(label: Text('Physical')), Chip(label: Text('Digital')), Chip(label: Text('Newest'))]),
      ),
    )));
    expect(find.text('All'), findsOneWidget);
    expect(t.takeException(), isNull);
    // RTL builds too.
    await t.pumpWidget(_wrap(SizedBox(height: 48, child: LuxeEdgeFade(child: ListView(scrollDirection: Axis.horizontal, children: const [Chip(label: Text('Digital'))]))), dir: TextDirection.rtl));
    expect(t.takeException(), isNull);
  });

  testWidgets('BuyerEmpty and BuyerError show text; Retry calls back', (t) async {
    var retried = 0;
    await t.pumpWidget(_wrap(Column(children: [
      const Expanded(child: BuyerEmpty(icon: Icons.chat_bubble_outline_rounded, title: 'No messages yet', body: 'Messages will show up here.')),
      Expanded(child: BuyerError(message: 'Could not load.', onRetry: () => retried++)),
    ])));
    expect(find.text('No messages yet'), findsOneWidget);
    await t.tap(find.byKey(const Key('buyerRetry')));
    expect(retried, 1);
  });

  testWidgets('CustomConfirmDialog: cancel pops, confirm runs the action', (t) async {
    var done = 0;
    await t.pumpWidget(GetMaterialApp(home: Builder(builder: (c) => Scaffold(body: Center(child: TextButton(onPressed: () => CustomConfirmDialog.show(c, title: 'Block this conversation?', message: 'You will no longer receive messages.', confirmLabel: 'Block', confirmColor: Colors.red, onConfirm: () => done++), child: const Text('open')))))));
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    expect(find.text('Block this conversation?'), findsOneWidget);
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(find.text('Block this conversation?'), findsNothing);
    expect(done, 0);
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await t.tap(find.text('Block'));
    await t.pumpAndSettle();
    expect(done, 1);
  });

  group('Contact us', () {
    setUp(() => Get.reset());

    testWidgets('priority note only for Premium members; validation messages; no overflow at 1.3', (t) async {
      await t.pumpWidget(_wrap(const ContactUsView(isPremium: false), scale: 1.3));
      await t.pump();
      expect(find.byKey(const Key('contactPriority')), findsNothing);
      await t.ensureVisible(find.byKey(const Key('contactSend')));
      await t.tap(find.byKey(const Key('contactSend')));
      await t.pump();
      expect(find.text('Please enter your name'), findsOneWidget);
      expect(find.text('Please enter your email'), findsOneWidget);
      expect(t.takeException(), isNull);
      Get.reset();
      await t.pumpWidget(_wrap(const ContactUsView(key: Key('p'), isPremium: true)));
      await t.pump();
      expect(find.byKey(const Key('contactPriority')), findsOneWidget);
    });

    testWidgets('success card replaces the form once the message is sent', (t) async {
      await t.pumpWidget(_wrap(const ContactUsView(isPremium: false)));
      await t.pump();
      Get.find<ContactUsController>().sent.value = true;
      await t.pump();
      expect(find.byKey(const Key('contactSuccess')), findsOneWidget);
      expect(find.text('Message sent'), findsOneWidget);
      expect(find.byKey(const Key('contactSend')), findsNothing);
    });
  });
}
