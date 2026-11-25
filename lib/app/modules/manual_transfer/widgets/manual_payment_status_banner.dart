import 'package:book_store_app/app/data/models/payment/manual_payment_model.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Pending / approved / rejected banner for a manual bank-transfer proof.
/// The messaging is shared by the status screen and anywhere else a buyer
/// needs to see "we're verifying your payment".
class ManualPaymentStatusBanner extends StatelessWidget {
  final ManualPaymentProof proof;
  const ManualPaymentStatusBanner({super.key, required this.proof});

  ({IconData icon, Color color, LuxeTone tone, String title, String body}) get _visual {
    if (proof.isApproved) {
      return (
        icon: Icons.check_circle_rounded,
        color: const Color(0xFF17A07A),
        tone: LuxeTone.ok,
        title: 'Payment confirmed',
        body: 'Your bank transfer has been verified — your order is confirmed.',
      );
    }
    if (proof.isRejected) {
      return (
        icon: Icons.error_rounded,
        color: const Color(0xFFDE4560),
        tone: LuxeTone.bad,
        title: 'Payment could not be verified',
        body: proof.rejectionReason?.isNotEmpty == true ? proof.rejectionReason! : 'Please re-upload your proof of payment.',
      );
    }
    return (
      icon: Icons.hourglass_top_rounded,
      color: const Color(0xFFB97A14),
      tone: LuxeTone.warn,
      title: "We're verifying your payment",
      body: "This usually takes a few hours. We'll notify you as soon as it's confirmed.",
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final v = _visual;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: v.color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: v.color.withValues(alpha: .35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(v.icon, color: v.color, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(v.title.tr, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: cs.onSurface)),
                const SizedBox(height: 2),
                // Server text (rejection reason) is shown as-is.
                Text(proof.isRejected && proof.rejectionReason?.isNotEmpty == true ? v.body : v.body.tr, style: TextStyle(fontSize: 13, height: 1.45, color: cs.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
