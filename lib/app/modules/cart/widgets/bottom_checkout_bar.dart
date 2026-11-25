import 'package:book_store_app/app/components/shimmer/shimmer_user_greeting.dart';
import 'package:book_store_app/app/data/services/currency_controller.dart';
import 'package:book_store_app/app/modules/cart/controllers/cart_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Summary + checkout. The subtotal is the sum of the server's unit prices
/// for the selected lines (as before); delivery and the final total are
/// worked out by the server at checkout, so they are not shown here.
class BottomCheckoutBar extends StatelessWidget {
  BottomCheckoutBar({super.key});
  final controller = Get.find<CartController>();

  CurrencyController get currencyController {
    if (!Get.isRegistered<CurrencyController>()) {
      Get.put(CurrencyController(), permanent: true);
    }
    return Get.find<CurrencyController>();
  }

  /// The server's cart total (GET /api/cart/get-cart `totalPrice`), used only
  /// when every line is selected and the server cart matches the screen.
  /// With a partial selection (or a guest's local cart) there is no server
  /// figure, so the number is labelled "Estimated subtotal".
  double? get _serverSubtotal {
    final server = controller.backendCart.value;
    if (server == null || controller.cartItems.isEmpty) return null;
    final allSelected = controller.cartItems.every((e) => e.isSelected);
    if (!allSelected || server.items.length != controller.cartItems.length) return null;
    return server.totalPrice;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Obx(
      () => controller.isLoading.value
          ? ShimmerUserGreeting()
          : Container(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 16),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .08), blurRadius: 24, offset: const Offset(0, -8))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Text((_serverSubtotal != null ? 'Sub Total' : 'Estimated subtotal').tr, style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant)),
                      const Spacer(),
                      Text(
                        currencyController.format(_serverSubtotal ?? controller.subtotal.value, controller.selectedCurrency),
                        style: TextStyle(fontFamily: Luxe.serif, fontSize: 22, fontWeight: FontWeight.w700, color: cs.onSurface),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text('Delivery'.tr, style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant)),
                      const Spacer(),
                      Text('Calculated at checkout'.tr, style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text('Final total confirmed at checkout.'.tr, style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Semantics(
                        label: 'Select All'.tr,
                        child: Row(
                          children: [
                            SizedBox(
                              width: 44,
                              height: 44,
                              child: Checkbox(
                                activeColor: Luxe.gold,
                                checkColor: Luxe.onGold,
                                value: controller.selectAll.value,
                                onChanged: (v) => controller.toggleSelectAll(v!),
                              ),
                            ),
                            Text('All'.tr, style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: LuxeButton(
                          label: (controller.isCheckingOut.value ? 'Creating checkout…' : 'Checkout').tr,
                          trailing: Icons.chevron_right_rounded,
                          loading: controller.isCheckingOut.value,
                          onPressed: (controller.subtotal.value == 0 || controller.isCheckingOut.value) ? null : controller.proceedToCheckout,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}
