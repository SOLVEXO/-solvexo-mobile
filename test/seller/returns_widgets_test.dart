import 'package:book_store_app/app/modules/seller_returns/controllers/seller_returns_controller.dart';
import 'package:book_store_app/app/modules/seller_returns/widgets/returns_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Widget _host(Widget child, double scale) => GetMaterialApp(
      home: MediaQuery(
        data: MediaQueryData(size: const Size(390, 844), textScaler: TextScaler.linear(scale)),
        child: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );

SellerReturnItem _item({String status = 'open'}) => SellerReturnItem.fromJson({
      'requestId': 'o1:i1',
      'source': 'return',
      'orderId': 'o1',
      'orderNumber': 'ORD-SEED-010-RETURN',
      'itemIds': ['i1'],
      'item': 'Noorani Qaida — Colour Coded Hardcover with a long name that wraps',
      'buyer': 'Sidra Khan',
      'reason': 'damaged',
      'reasonLabel': 'Damaged',
      'status': status,
      'requestedAt': DateTime.now().subtract(const Duration(hours: 3)).toIso8601String(),
      'respondBy': DateTime.now().add(const Duration(hours: 21)).toIso8601String(),
    });

void main() {
  tearDown(Get.reset);

  for (final scale in [1.0, 1.3]) {
    group('returns at $scale', () {
      testWidgets('card shows the respond-by pill and Approve / Reject when open', (t) async {
        final c = SellerReturnsController();
        await t.pumpWidget(_host(ReturnCard(item: _item(), controller: c), scale));
        expect(find.text('#ORD-SEED-010-RETURN'), findsOneWidget);
        expect(find.textContaining('Respond in'), findsOneWidget);
        expect(find.text('Approve'), findsOneWidget);
        expect(find.text('Reject'), findsOneWidget);
        expect(t.takeException(), isNull);
      });

      testWidgets('an approved card offers the details drawer, not Approve', (t) async {
        final c = SellerReturnsController();
        await t.pumpWidget(_host(ReturnCard(item: _item(status: 'approved'), controller: c), scale));
        expect(find.text('Details and next step'), findsOneWidget);
        expect(find.text('Approve'), findsNothing);
      });

      testWidgets('reject sheet: under 10 characters shows the error and does not submit', (t) async {
        final c = SellerReturnsController();
        await t.pumpWidget(_host(RejectReturnSheet(item: _item(), controller: c), scale));
        await t.enterText(find.byKey(const Key('rejectReason')), 'too short');
        await t.tap(find.text('Reject return'));
        await t.pump(const Duration(milliseconds: 300));
        expect(find.textContaining('at least 10 characters'), findsWidgets);
        expect(c.isProcessing(_item()), isFalse);
        expect(t.takeException(), isNull);
      });
    });
  }
}
