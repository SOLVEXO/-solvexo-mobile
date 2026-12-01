import 'dart:convert';
import 'dart:io';

import 'package:book_store_app/app/modules/cart/models/cart_response_model.dart';
import 'package:book_store_app/app/modules/cart/utils/cart_subtotal.dart';
import 'package:book_store_app/app/modules/checkout/models/create_checkout_response.dart';
import 'package:book_store_app/app/modules/checkout/utils/checkout_fx.dart';
import 'package:book_store_app/app/modules/checkout/utils/checkout_money.dart';
import 'package:book_store_app/core/i18n/app_translations.dart';
import 'package:book_store_app/utils/money.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:book_store_app/app/data/services/currency_controller.dart';

/// Real API answers captured from the local API for the same cart
/// (1 digital $5 + 2 physical $12), once with a PKR display/charge currency
/// and once with USD.
Map<String, dynamic> _json(String f) => jsonDecode(File('test/fixtures/$f').readAsStringSync()) as Map<String, dynamic>;
CartResponseModel _cart(String f) => CartResponseModel.fromJson(Map<String, dynamic>.from(_json(f)['data'] as Map));
CreateCheckoutResponse _checkout(String f) => CreateCheckoutResponse.fromJson(Map<String, dynamic>.from(_json(f)['data'] as Map));

class _Currency extends CurrencyController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('cart: lines, subtotal and total share ONE currency (the server display currency)', () {
    for (final c in [(file: 'cart_unified_pkr_display.json', cur: 'PKR', lines: ['Rs 1,384', 'Rs 3,321'], total: 'Rs 8,026'), (file: 'cart_unified_usd_display.json', cur: 'USD', lines: ['\$5.00', '\$12.00'], total: '\$29.00')]) {
      test('${c.cur} display', () {
        final cart = _cart(c.file);
        expect(cart.displayCurrency, c.cur);
        final lines = [for (final i in cart.items) CartSubtotal.lineText(i, cart.displayCurrency, Money.format)];
        expect(lines, c.lines); // never the line's native "$12.00" beside "Rs ..." totals
        final all = CartSubtotal.resolve(server: cart, screenItems: cart.items, estimated: 999);
        expect(all.isServer, isTrue);
        expect(Money.format(all.amount, all.currency), c.total);
      });
      test('${c.cur} display: a partial selection stays in the same currency', () {
        final cart = _cart(c.file);
        final items = [cart.items.first.copyWith(isSelected: true), cart.items.last.copyWith(isSelected: false)];
        final r = CartSubtotal.resolve(server: cart, screenItems: items, estimated: 999);
        expect(r.isServer, isFalse);
        expect(r.currency, c.cur);
        expect(r.amount, cart.items.first.displayPrice);
      });
    }
    test('a guest cart (no server display price) keeps the device path', () {
      final i = CartItem(productId: 'p', productVariantId: 'v', name: 'x', price: 5, quantity: 1, images: const []);
      expect(CartSubtotal.lineText(i, null, Money.format), isNull);
    });
  });

  group('checkout: every line, the subtotal and the total are in the charge currency', () {
    for (final c in [(file: 'create_checkout_pkr_display.json', cur: 'PKR', lines: ['Rs 1,384', 'Rs 6,642'], total: 'Rs 8,026'), (file: 'create_checkout_usd_display.json', cur: 'USD', lines: ['\$5.00', '\$24.00'], total: '\$29.00')]) {
      test(c.cur, () {
        final r = _checkout(c.file);
        expect(r.checkout.currency, c.cur);
        final items = r.checkout.items.map((e) => e.toCheckoutItem()).toList();
        final lines = [for (final i in items) CheckoutMoney.line(i, c.cur, fx: r.checkout.fxSnapshots)];
        expect(lines, c.lines);
        final sum = items.fold<double>(0, (a, e) => a + CheckoutFx.convert(e.price * e.quantity, e.currency, c.cur, r.checkout.fxSnapshots));
        expect(sum, r.checkout.subtotal); // our line sum equals the server's own subtotal
        expect(CheckoutMoney.summary(r.summary.totalAmount, c.cur), c.total);
      });
    }
    test('a missing rate never guesses: the line keeps its own currency label', () {
      final r = _checkout('create_checkout_pkr_display.json');
      final item = r.checkout.items.first.toCheckoutItem();
      expect(CheckoutMoney.line(item, 'PKR'), '\$5.00');
    });
  });

  group('"Approx." line', () {
    const rates = {'PKR': 276.761271, 'USD': 1.0};
    test('USD charge, PKR display -> Approx. Rs', () {
      expect(CheckoutMoney.approxLine(29, 'USD', 'PKR', rates), 'Rs 8,026');
    });
    test('PKR charge, USD display -> Approx. \$', () {
      expect(CheckoutMoney.approxLine(8026, 'PKR', 'USD', rates), '\$29.00');
    });
    test('a PKR zone price in a USD checkout -> the server-rate approximation (not "Rs 280" beside \$ totals)', () {
      expect(CheckoutFx.approx(280, 'PKR', 'USD', rates), 1.01);
    });
    test('same currency or unknown rate -> nothing', () {
      expect(CheckoutMoney.approxLine(29, 'USD', 'USD', rates), isNull);
      expect(CheckoutMoney.approxLine(29, 'USD', 'PKR', const {}), isNull);
    });
    test('Urdu has the sentence and the amount slot', () {
      final ur = AppTranslations().keys['ur_PK']!['Approx. @s in your currency'];
      expect(ur, isNotNull);
      expect(ur, contains('@s'));
      expect(ur!.replaceAll('@s', 'Rs 8,026'), contains('Rs 8,026'));
    });
  });

  group('display currency follows the account', () {
    test('a guest default PKR becomes the account USD after login; unsupported/same values change nothing', () async {
      SharedPreferences.setMockInitialValues({});
      final c = _Currency();
      expect(c.selectedCurrency.value, 'PKR'); // guest default
      await c.adoptAccountCurrency('USD');
      expect(c.selectedCurrency.value, 'USD');
      await c.adoptAccountCurrency(null);
      await c.adoptAccountCurrency('EUR');
      expect(c.selectedCurrency.value, 'USD');
    });
  });
}
