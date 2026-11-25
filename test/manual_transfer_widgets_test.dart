import 'dart:io';

import 'package:book_store_app/app/data/models/payment/manual_payment_model.dart';
import 'package:book_store_app/app/modules/manual_transfer/widgets/bank_detail_card.dart';
import 'package:book_store_app/app/modules/manual_transfer/widgets/manual_payment_status_banner.dart';
import 'package:book_store_app/app/modules/manual_transfer/widgets/proof_upload_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Widget _wrap(Widget child) => GetMaterialApp(home: Scaffold(body: SingleChildScrollView(child: child)));

ManualPaymentProof _proof(String status, {String? reason}) => ManualPaymentProof(
      id: 'p1',
      checkoutId: 'c1',
      orderIds: const ['o1'],
      amountUSD: 1.16,
      amountPKR: 320,
      fxRateUsed: 276.39,
      status: status,
      rejectionReason: reason,
      reuploadCount: 0,
      createdAt: DateTime(2026, 11, 25),
    );

void main() {
  testWidgets('proof card: empty state invites an upload and taps through', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_wrap(ProofUploadTile(file: null, onTap: () => taps++)));
    expect(find.text('Upload screenshot or receipt'), findsOneWidget);
    await tester.tap(find.text('Upload screenshot or receipt'));
    expect(taps, 1);
  });

  testWidgets('proof card: a picked file shows a 44px remove button', (tester) async {
    var removed = 0;
    final f = File('test/fixtures/orders_by_checkout_response.json'); // any file: Image.file just fails to decode
    await tester.pumpWidget(_wrap(ProofUploadTile(file: f, onTap: () {}, onRemove: () => removed++)));
    final remove = find.bySemanticsLabel('Remove');
    expect(remove, findsOneWidget);
    expect(tester.getSize(remove).width, greaterThanOrEqualTo(44));
    await tester.tap(find.byIcon(Icons.close_rounded));
    expect(removed, 1);
  });

  testWidgets('bank details: filled fields only, instructions shown', (tester) async {
    const d = ManualPaymentBankDetails(bankName: 'Test Bank', iban: 'PK00TEST', instructions: 'Use your order number', usdToPkrRate: 278);
    await tester.pumpWidget(_wrap(const BankDetailCard(details: d, instructions: 'Use your order number')));
    expect(find.text('Test Bank'), findsOneWidget);
    expect(find.text('PK00TEST'), findsOneWidget);
    expect(find.text('Use your order number'), findsOneWidget);
    expect(find.byIcon(Icons.copy_rounded), findsNWidgets(2));
  });

  testWidgets('bank details: empty config says details are being set up', (tester) async {
    await tester.pumpWidget(_wrap(const BankDetailCard(details: ManualPaymentBankDetails.empty)));
    expect(find.textContaining('being set up'), findsOneWidget);
  });

  testWidgets('status banner: pending, approved and rejected (server reason shown as-is)', (tester) async {
    await tester.pumpWidget(_wrap(ManualPaymentStatusBanner(proof: _proof('pending'))));
    expect(find.text("We're verifying your payment"), findsOneWidget);
    await tester.pumpWidget(_wrap(ManualPaymentStatusBanner(proof: _proof('approved'))));
    expect(find.text('Payment confirmed'), findsOneWidget);
    await tester.pumpWidget(_wrap(ManualPaymentStatusBanner(proof: _proof('rejected', reason: 'Blurry receipt'))));
    expect(find.text('Payment could not be verified'), findsOneWidget);
    expect(find.text('Blurry receipt'), findsOneWidget);
  });
}
