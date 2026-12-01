import 'package:book_store_app/app/modules/cart/models/cart_response_model.dart';

/// Which subtotal the cart shows (display only; nothing is calculated).
///
/// * `server`: the server's cart total (GET /api/cart/unified `grandTotal`,
///   already in the buyer's display currency [currency]), used only when every
///   line is selected and the server cart matches the screen.
/// * otherwise `estimated`: the sum of the selected lines' unit prices,
///   labelled "Estimated subtotal". When the server sent each line's
///   display-currency price, that sum is in the same currency as the lines
///   shown; otherwise (guest cart) it stays in the lines' native currency.
class CartSubtotal {
  const CartSubtotal.server(this.amount, this.currency) : isServer = true;
  const CartSubtotal.estimated(this.amount, [this.currency]) : isServer = false;

  final double amount;
  final String? currency;
  final bool isServer;

  static CartSubtotal resolve({
    required CartResponseModel? server,
    required List<CartItem> screenItems,
    required double estimated,
  }) {
    if (server != null &&
        server.totalPrice > 0 && // add-to-cart responses carry no total (0)
        (server.displayCurrency ?? '').isNotEmpty &&
        screenItems.isNotEmpty &&
        screenItems.every((e) => e.isSelected) &&
        server.items.length == screenItems.length) {
      return CartSubtotal.server(server.totalPrice, server.displayCurrency);
    }
    final shown = server?.displayCurrency ?? '';
    final selected = screenItems.where((e) => e.isSelected).toList();
    if (shown.isNotEmpty && selected.isNotEmpty && selected.every((e) => e.displayPrice != null)) {
      return CartSubtotal.estimated(selected.fold<double>(0, (a, e) => a + e.displayPrice! * e.quantity), shown);
    }
    return CartSubtotal.estimated(estimated);
  }

  /// A line's unit price exactly as the server converted it, or null when the
  /// server sent none (guest cart) and the caller falls back to its own path.
  static String? lineText(CartItem item, String? displayCurrency, String Function(num, String?) format) {
    final p = item.displayPrice;
    if (p == null || (displayCurrency ?? '').isEmpty) return null;
    return format(p, displayCurrency);
  }
}
