import 'package:book_store_app/app/modules/payment/models/payment_success_args.dart';
import 'package:book_store_app/app/modules/payment/views/payment_success_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  tearDown(Get.reset);

  Future<void> open(WidgetTester tester, PaymentSuccessArgs args) async {
    await tester.pumpWidget(const GetMaterialApp(home: SizedBox()));
    Get.to(() => PaymentSuccessView(), arguments: args);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('shows the order placed message and both actions', (tester) async {
    await open(tester, const PaymentSuccessArgs(orderIds: ['o1']));
    expect(find.text('Order placed!'), findsOneWidget);
    expect(find.text('Track order'), findsOneWidget);
    expect(find.text('Continue Shopping'), findsOneWidget);
    expect(find.textContaining('in cash'), findsNothing);
  });

  testWidgets('COD amount is the server value, and no orders hides Track order', (tester) async {
    await open(tester, const PaymentSuccessArgs(codAmountDue: 320, currency: 'PKR'));
    expect(find.textContaining('in cash'), findsOneWidget);
    expect(find.text('Track order'), findsNothing);
  });
}
