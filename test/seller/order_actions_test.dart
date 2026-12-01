import 'package:book_store_app/app/modules/seller_orders/controllers/seller_orders_controller.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _order(String status, {String paymentType = 'cash_on_delivery', bool paid = false}) => {
      'orderId': 'o1',
      'orderNumber': 'AI-ORD-0001',
      'customer': {'name': 'Test Buyer', 'email': 'b@edudeen.test'},
      'product': 'Geometry Set',
      'itemCount': 1,
      'type': 'physical',
      'fulfillmentMode': 'seller',
      'productType': 'physical',
      'date': '2026-12-01T08:00:00.000Z',
      'amount': 24,
      'currency': 'USD',
      'status': status,
      'isPaid': paid,
      'paymentType': paymentType,
    };

void main() {
  test('a cancelled package offers neither Update status nor Mark as paid (the API refuses both)', () {
    final o = SellerOrder.fromApiJson(_order('cancelled'));
    expect(o.canUpdateStatus, isFalse);
    expect(o.canMarkPaid, isFalse);
  });

  test('an open seller-collected COD package still offers both; a completed one offers neither', () {
    final open = SellerOrder.fromApiJson(_order('pending'));
    expect(open.canUpdateStatus, isTrue);
    expect(open.canMarkPaid, isTrue);
    final done = SellerOrder.fromApiJson(_order('completed'));
    expect(done.canUpdateStatus, isFalse);
    expect(done.canMarkPaid, isFalse);
  });
}
