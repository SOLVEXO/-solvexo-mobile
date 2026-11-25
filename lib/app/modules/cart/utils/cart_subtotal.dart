import 'package:book_store_app/app/modules/cart/models/cart_response_model.dart';

/// Which subtotal the cart shows (display only; nothing is calculated).
///
/// * `server`: the server's cart total (GET /api/cart/unified `grandTotal`,
///   already in the buyer's display currency [currency]), used only when every
///   line is selected and the server cart matches the screen.
/// * otherwise `estimated`: the sum of the selected lines' unit prices (native
///   currency), labelled "Estimated subtotal".
class CartSubtotal {
  const CartSubtotal.server(this.amount, this.currency) : isServer = true;
  const CartSubtotal.estimated(this.amount) : isServer = false, currency = null;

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
    return CartSubtotal.estimated(estimated);
  }
}
