import 'package:book_store_app/app/modules/payment/controllers/payment_success_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/utils/currency_formatter.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Post-checkout screen — shown identically after COD and online (Stripe)
/// orders since [CheckoutController.onPaymentSuccess] is the single hand-off
/// point for both. Gold check that draws in, a confetti burst, the number of
/// orders created, the COD amount due (server value) and the two ways out.
/// The per-package payment status and Download shortcut are not shown: the
/// hand-off carries only order ids and the COD amount, and nothing is faked.
class PaymentSuccessView extends StatelessWidget {
  PaymentSuccessView({super.key});

  final controller = Get.put(PaymentSuccessController());

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Scaffold(
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: controller.confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              numberOfParticles: reduce ? 0 : 26,
              maxBlastForce: 28,
              minBlastForce: 10,
              gravity: 0.25,
              shouldLoop: false,
              colors: const [Luxe.gold, Luxe.goldLight, Luxe.royal, Luxe.brand, Luxe.ivory],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const _GoldCheck(),
                  const SizedBox(height: 28),
                  LuxeRise(
                    order: 1,
                    child: Text('Order placed!'.tr,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontFamily: Luxe.serif, fontSize: 36, height: 1.15, fontWeight: FontWeight.w700, color: cs.onSurface)),
                  ),
                  const SizedBox(height: 10),
                  LuxeRise(
                    order: 2,
                    child: Text(
                      controller.orderIds.length > 1
                          ? '${controller.orderIds.length} ${'orders have been confirmed and are being prepared.'.tr}'
                          : 'Your order has been confirmed and is being prepared.'.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, height: 1.5, color: cs.onSurfaceVariant),
                    ),
                  ),
                  if (controller.codAmountDue != null) ...[
                    const SizedBox(height: 16),
                    LuxeRise(
                      order: 2,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Luxe.gold.withValues(alpha: .12),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Luxe.gold.withValues(alpha: .45)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.payments_outlined, color: Luxe.goldDeep),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                // Server amount, formatted only.
                                '${'Pay'.tr} ${CurrencyFormatter.amount(controller.codAmountDue!, controller.currency)} ${'in cash when your physical order is delivered.'.tr}',
                                style: TextStyle(fontSize: 13.5, height: 1.4, color: cs.onSurface),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 28),
                  LuxeRise(
                    order: 3,
                    child: Column(
                      children: [
                        if (controller.hasOrders) ...[
                          LuxeButton(label: 'Track order'.tr, icon: Icons.local_shipping_outlined, onPressed: controller.viewOrderDetails),
                          const SizedBox(height: 10),
                        ],
                        LuxeButton(label: 'Continue Shopping'.tr, style: LuxeButtonStyle.ghost, onPressed: controller.continueShopping),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Gold disc that pops in, then the tick draws itself (about 600 ms total).
class _GoldCheck extends StatelessWidget {
  const _GoldCheck();

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduce ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (_, t, __) {
        final pop = Curves.easeOutBack.transform(Luxe.seg(t, 0, .6));
        final tick = Luxe.seg(t, .45, 1, Curves.easeOut);
        return Transform.scale(
          scale: pop,
          child: Container(
            width: 132,
            height: 132,
            decoration: BoxDecoration(gradient: Luxe.goldGradient, shape: BoxShape.circle, boxShadow: Luxe.shadowGold),
            child: CustomPaint(painter: _TickPainter(tick)),
          ),
        );
      },
    );
  }
}

class _TickPainter extends CustomPainter {
  _TickPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final path = Path()
      ..moveTo(w * .32, w * .52)
      ..lineTo(w * .45, w * .65)
      ..lineTo(w * .70, w * .38);
    final paint = Paint()
      ..color = Luxe.onGold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final m in path.computeMetrics()) {
      canvas.drawPath(m.extractPath(0, m.length * progress), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _TickPainter old) => old.progress != progress;
}
