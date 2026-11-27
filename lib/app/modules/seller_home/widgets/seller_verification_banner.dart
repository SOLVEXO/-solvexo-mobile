import 'package:book_store_app/app/modules/seller_home/controllers/seller_home_controller.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Store-status banner on the dashboard.
///
/// Business verification (KYC) is retired (docs §11): new stores are
/// `active` at once. Only legacy stores can still be `pending` (waiting for
/// an admin in Store approvals) or `rejected`/`suspended`; nothing for the
/// seller to submit, so the banner explains and offers Support.
class SellerVerificationBanner extends StatelessWidget {
  const SellerVerificationBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SellerHomeController>();
    return Obx(() {
      final status = controller.storeStatus.value;
      if (status.isEmpty || status == 'active') return const SizedBox.shrink();
      final reason = controller.storeRejectionReason.value;
      final (String title, String body) = switch (status) {
        'pending' => (
            'Waiting for Edudeen approval',
            'Your store is not visible to buyers yet. No action is needed from you.',
          ),
        'suspended' => (
            'Store suspended',
            'Buyers cannot see your store. Contact Edudeen support to resolve this.',
          ),
        _ => (
            'Store not approved',
            reason.isNotEmpty
                ? reason
                : 'Contact Edudeen support to find out what to change.',
          ),
      };
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
        child: SellerNoteCard(
          tone: status == 'pending' ? LuxeTone.blue : LuxeTone.bad,
          icon: status == 'pending' ? Icons.hourglass_top_rounded : Icons.report_gmailerrorred_rounded,
          title: title,
          text: body,
          action: status == 'pending'
              ? null
              : LuxeButton(label: 'Contact support', style: LuxeButtonStyle.ghost, expand: false, height: 44, onPressed: () => Get.toNamed(Routes.supportChat)),
        ),
      );
    });
  }
}
