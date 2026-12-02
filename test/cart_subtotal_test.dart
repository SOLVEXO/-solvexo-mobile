import 'dart:convert';
import 'dart:io';

import 'package:book_store_app/app/modules/cart/models/cart_response_model.dart';
import 'package:book_store_app/app/modules/cart/utils/cart_subtotal.dart';
import 'package:flutter_test/flutter_test.dart';

/// Real GET /api/cart/unified response (test buyer, 3 x one PKR item; ids
/// redacted). `grandTotal` is in the buyer's display currency (USD) while the
/// line is in PKR.
CartResponseModel _server() => CartResponseModel.fromJson(Map<String, dynamic>.from((jsonDecode(File('test/fixtures/cart_unified_response.json').readAsStringSync()) as Map)['data'] as Map));

void main() {
  test('parses the real unified cart: server total, its currency, native line price', () {
    final c = _server();
    expect(c.totalPrice, 3.47);
    expect(c.displayCurrency, 'USD');
    expect(c.items.single.currency, 'PKR');
    expect(c.items.single.price, 320);
    expect(c.items.single.quantity, 3);
  });

  test('all lines selected -> the server total in its own currency', () {
    final c = _server();
    final r = CartSubtotal.resolve(server: c, screenItems: c.items.map((e) => e.copyWith(isSelected: true)).toList(), estimated: 960);
    expect(r.isServer, isTrue);
    expect(r.amount, 3.47);
    expect(r.currency, 'USD');
  });

  test('partial selection -> estimated (the device sum)', () {
    final c = _server();
    final r = CartSubtotal.resolve(server: c, screenItems: c.items.map((e) => e.copyWith(isSelected: false)).toList(), estimated: 0);
    expect(r.isServer, isFalse);
  });

  test('an add-to-cart style response (total 0) never shows a server 0', () {
    final c = _server();
    final zero = CartResponseModel(userId: 'u', items: c.items, totalItems: 3, totalPrice: 0, displayCurrency: 'USD');
    final r = CartSubtotal.resolve(server: zero, screenItems: c.items.map((e) => e.copyWith(isSelected: true)).toList(), estimated: 960);
    expect(r.isServer, isFalse);
    // The estimate now sums the server's display-currency line prices, so it
    // is in the same currency as the lines on screen (not the device sum 960).
    expect(r.currency, 'USD');
    expect(r.amount, closeTo(3.48, 0.01));
  });

  test('guest / no server cart -> estimated', () {
    expect(CartSubtotal.resolve(server: null, screenItems: const [], estimated: 5).isServer, isFalse);
  });
}
