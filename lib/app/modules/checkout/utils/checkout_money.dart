import 'package:book_store_app/app/modules/checkout/models/checkout_item_model.dart';
import 'package:book_store_app/utils/money.dart';

/// Display-only money text for the checkout screen (docs Part B 2.2 formatter).
/// Nothing is calculated except `unit price x quantity`, which the screen
/// already showed; amounts and currencies are the server's.
class CheckoutMoney {
  CheckoutMoney._();

  /// A line's total in the LINE's own currency (falls back to the checkout's
  /// when the server did not send one). Line prices are denominated in the
  /// seller's currency, not necessarily the checkout's.
  static String line(CheckoutItem i, String checkoutCurrency, {bool original = false}) {
    final unit = original ? (i.originalPrice ?? i.price) : i.price;
    return Money.format(unit * i.quantity, i.currency ?? checkoutCurrency);
  }

  /// A summary amount in the checkout's currency.
  static String summary(num amount, String checkoutCurrency) => Money.format(amount, checkoutCurrency);

  /// The one currency all lines share, or null when they differ / are unknown.
  static String? sharedLineCurrency(Iterable<CheckoutItem> items) {
    final set = items.map((e) => e.currency).toSet();
    return set.length == 1 ? set.first : null;
  }
}
