import 'dart:convert';
import 'dart:io';

import 'package:book_store_app/app/data/services/currency_controller.dart';
import 'package:book_store_app/app/modules/checkout/models/checkout_item_model.dart';
import 'package:book_store_app/app/modules/checkout/models/create_checkout_response.dart';
import 'package:book_store_app/app/modules/checkout/utils/checkout_fx.dart';
import 'package:book_store_app/app/modules/checkout/utils/checkout_money.dart';
import 'package:book_store_app/utils/money.dart';
import 'package:flutter_test/flutter_test.dart';

class _Currency extends CurrencyController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

/// Real POST /api/checkout/create-checkout response (buyNow, test buyer,
/// personal ids redacted): the checkout is in USD while the line is PKR.
Map<String, dynamic> _fixture() => jsonDecode(File('test/fixtures/create_checkout_response.json').readAsStringSync())['data'] as Map<String, dynamic>;

void main() {
  test('the one formatter: PKR "Rs 1,440", USD "\$12.50"', () {
    expect(Money.format(1440, 'PKR'), 'Rs 1,440');
    expect(Money.format(12.5, 'USD'), '\$12.50');
  });

  test('real checkout: one currency on the screen (the PKR line is shown in the USD checkout currency)', () {
    final data = _fixture();
    final checkout = data['checkout'] as Map<String, dynamic>;
    final item = CheckoutItem.fromJson(Map<String, dynamic>.from((checkout['items'] as List).first as Map));
    final currency = checkout['currency'] as String;

    expect(currency, 'USD');
    expect(item.currency, 'PKR');
    final fx = FxRate.parseList(checkout['fxSnapshots']);
    expect(CheckoutMoney.line(item, currency, fx: fx), '\$1.16'); // the server's own subtotal, not "Rs 320" beside a "\$" total
    expect(CheckoutMoney.summary((data['summary'] as Map)['totalAmount'] as num, currency), startsWith('\$'));
    expect(CheckoutMoney.sharedLineCurrency([item]), 'PKR');
  });

  test('the full parse path keeps the line currency (CreateCheckoutResponse -> CheckoutItem)', () {
    final r = CreateCheckoutResponse.fromJson(_fixture());
    final item = r.checkout.items.first.toCheckoutItem();
    expect(r.checkout.currency, 'USD');
    expect(item.currency, 'PKR');
    expect(CheckoutMoney.line(item, r.checkout.currency, fx: r.checkout.fxSnapshots), '\$1.16');
    expect(r.checkout.fxSnapshots, isNotEmpty);
  });

  test('line falls back to the checkout currency when the server sends none', () {
    final item = CheckoutItem(name: 'x', image: '', price: 5, quantity: 2);
    expect(CheckoutMoney.line(item, 'USD'), '\$10.00');
    expect(CheckoutMoney.sharedLineCurrency([item]), isNull);
  });

  test('Cart / Product use the same formatter (display currency PKR)', () {
    final c = _Currency();
    c.selectedCurrency.value = 'PKR';
    expect(c.format(320, 'PKR'), 'Rs 320');
  });
}
