import 'package:book_store_app/app/modules/checkout/models/checkout_item_model.dart';
import 'package:book_store_app/app/modules/checkout/utils/checkout_fx.dart';
import 'package:book_store_app/utils/money.dart';

/// Display-only money text for the checkout screen (docs Part B 2.2 formatter).
/// Nothing is calculated except `unit price x quantity`, which the screen
/// already showed; amounts and currencies are the server's.
class CheckoutMoney {
  CheckoutMoney._();

  /// A line's total in the CHECKOUT's currency (one currency on the screen):
  /// a line priced in another currency is expressed with the rates the server
  /// froze on this checkout. With no rate it falls back to the line's own
  /// currency label, never a guessed conversion.
  static String line(CheckoutItem i, String checkoutCurrency, {bool original = false, List<FxRate> fx = const []}) {
    final unit = original ? (i.originalPrice ?? i.price) : i.price;
    final own = i.currency ?? checkoutCurrency;
    if (CheckoutFx.canConvert(own, checkoutCurrency, fx)) {
      return Money.format(CheckoutFx.convert(unit * i.quantity, own, checkoutCurrency, fx), checkoutCurrency);
    }
    return Money.format(unit * i.quantity, own);
  }

  /// "Approx. Rs 8,026 in your currency" (null when nothing to show).
  static String? approxLine(num total, String chargeCurrency, String? displayCurrency, Map<String, double> displayRates) {
    final v = CheckoutFx.approx(total, chargeCurrency, displayCurrency, displayRates);
    return v == null ? null : Money.format(v, displayCurrency);
  }

  /// A summary amount in the checkout's currency.
  static String summary(num amount, String checkoutCurrency) => Money.format(amount, checkoutCurrency);

  /// The one currency all lines share, or null when they differ / are unknown.
  static String? sharedLineCurrency(Iterable<CheckoutItem> items) {
    final set = items.map((e) => e.currency).toSet();
    return set.length == 1 ? set.first : null;
  }
}
