import 'package:book_store_app/app/modules/checkout/models/shipping_options_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a national zone (null province and city) parses', () {
    final z = ShippingZoneModel.fromJson({
      '_id': 'z1',
      'country': 'Pakistan',
      'province': null,
      'city': null,
      'shippingPrice': 280,
      'estimatedDeliveryTime': '3-5 days',
      'status': 'active',
      'isDelete': false,
      'createdAt': '2026-11-25T10:35:38.253Z',
      'updatedAt': '2026-11-25T10:35:38.253Z',
    });
    expect(z.province, '');
    expect(z.city, '');
    expect(z.shippingPrice, 280);
  });
}
