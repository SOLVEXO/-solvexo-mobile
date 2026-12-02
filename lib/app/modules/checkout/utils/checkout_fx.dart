/// One frozen rate of a checkout: how many units of [currency] make 1 USD
/// (`fxSnapshots[]` of POST /api/checkout/create-checkout).
class FxRate {
  const FxRate(this.currency, this.ratePerUSD);
  final String currency;
  final double ratePerUSD;

  static List<FxRate> parseList(dynamic raw) {
    if (raw is! List) return const [];
    return [
      for (final e in raw)
        if (e is Map && e['currency'] is String && e['ratePerUSD'] is num) FxRate(e['currency'] as String, (e['ratePerUSD'] as num).toDouble()),
    ];
  }
}

/// Display-only conversion with the rates the SERVER froze on this checkout
/// (same arithmetic and rounding as the API's `convertWithSnapshots`), so
/// every line on the screen is in the checkout's currency. The charged
/// amounts (subtotal, shipping, total) are never recomputed from this.
class CheckoutFx {
  CheckoutFx._();

  static double? _rate(String currency, List<FxRate> rates) {
    if (currency.toUpperCase() == 'USD') return 1;
    for (final r in rates) {
      if (r.currency.toUpperCase() == currency.toUpperCase() && r.ratePerUSD > 0) return r.ratePerUSD;
    }
    return null;
  }

  /// [amount] in [from] expressed in [to]; the amount itself when the
  /// currencies match or a rate is missing (never a guess).
  static double convert(num amount, String? from, String to, List<FxRate> rates) {
    if (from == null || from.isEmpty || from.toUpperCase() == to.toUpperCase()) return amount.toDouble();
    final f = _rate(from, rates);
    final t = _rate(to, rates);
    if (f == null || t == null) return amount.toDouble();
    final v = amount / f * t;
    return to.toUpperCase() == 'PKR' ? v.roundToDouble() : (v * 100).round() / 100;
  }

  /// True when [from] can be shown in [to] (same currency, or both rates known).
  static bool canConvert(String? from, String to, List<FxRate> rates) =>
      from == null || from.isEmpty || from.toUpperCase() == to.toUpperCase() || (_rate(from, rates) != null && _rate(to, rates) != null);

  /// The "Approx. ... in your currency" amount: the charged [total] (in
  /// [chargeCurrency]) in the buyer's [displayCurrency], from the display
  /// rates the server publishes ([displayRates]: units per 1 USD). Null when
  /// both currencies are the same or a rate is unknown.
  static double? approx(num total, String chargeCurrency, String? displayCurrency, Map<String, double> displayRates) {
    if (displayCurrency == null || displayCurrency.isEmpty || displayCurrency.toUpperCase() == chargeCurrency.toUpperCase()) return null;
    double? rate(String c) => c.toUpperCase() == 'USD' ? 1 : displayRates[c.toUpperCase()] ?? displayRates[c];
    final f = rate(chargeCurrency);
    final t = rate(displayCurrency);
    if (f == null || t == null || f <= 0) return null;
    final v = total / f * t;
    return displayCurrency.toUpperCase() == 'PKR' ? v.roundToDouble() : (v * 100).round() / 100;
  }
}
