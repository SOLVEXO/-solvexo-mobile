import 'package:book_store_app/app/base_view/base_view_screen.dart';
import 'package:book_store_app/app/components/custom_refresh_wrapper.dart';
import 'package:book_store_app/app/data/models/payment/manual_payment_model.dart';
import 'package:book_store_app/app/modules/manual_transfer/controllers/manual_transfer_status_controller.dart';
import 'package:book_store_app/app/modules/manual_transfer/widgets/manual_payment_status_banner.dart';
import 'package:book_store_app/app/modules/manual_transfer/widgets/proof_upload_tile.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/utils/money.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Shows a submitted bank-transfer proof's review status — pending
/// ("we're verifying"), approved (order confirmed), or rejected (reason +
/// re-upload form right here). Reached either immediately after submission
/// or later by re-opening a pending order.
class ManualTransferStatusView extends StatelessWidget {
  ManualTransferStatusView({super.key});

  final controller = Get.put(ManualTransferStatusController());

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return BaseViewScreen(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      screenName: "Payment Status",
      showCustomAppBar: true,
      hasBackButton: false,
      child: Obx(() {
        final proof = controller.proof.value;
        if (proof == null) {
          return controller.isRefreshing.value
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 80),
                  child: Center(child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Luxe.gold))),
                )
              : Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text('Payment proof not found'.tr, style: TextStyle(fontSize: 16, color: cs.onSurfaceVariant)),
                      const SizedBox(height: 14),
                      LuxeButton(label: 'Retry'.tr, icon: Icons.refresh_rounded, expand: false, onPressed: controller.refresh),
                    ]),
                  ),
                );
        }

        return CustomRefreshWrapper(
          onRefresh: controller.refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LuxeRise(child: ManualPaymentStatusBanner(proof: proof)),
                const SizedBox(height: 16),
                LuxeRise(order: 1, child: _summaryCard(context, proof)),
                const SizedBox(height: 18),
                if (proof.isRejected) _ReuploadSection(controller: controller),
                if (!proof.isRejected) LuxeButton(label: 'Continue Shopping'.tr, onPressed: () => Get.offAllNamed(Routes.mainHome)),
              ],
            ),
          ),
        );
      }),
    );
  }

  // Amounts are the server's (amountPKR / amountUSD), formatted only.
  Widget _summaryCard(BuildContext context, ManualPaymentProof proof) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: .7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Order Summary'.tr, style: TextStyle(fontFamily: Luxe.serif, fontSize: 20, fontWeight: FontWeight.w700, color: cs.onSurface)),
          const SizedBox(height: 8),
          _row(context, 'Amount transferred', Money.format(proof.amountPKR, 'PKR')),
          _row(context, 'USD equivalent', Money.usd(proof.amountUSD)),
          if (proof.transactionReference != null && proof.transactionReference!.isNotEmpty) _row(context, 'Reference', proof.transactionReference!),
          _row(context, 'Orders', '${proof.orderIds.length}'),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label.tr, style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant)),
          Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: cs.onSurface)),
        ],
      ),
    );
  }
}

class _ReuploadSection extends StatelessWidget {
  final ManualTransferStatusController controller;
  const _ReuploadSection({required this.controller});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Re-upload Proof'.tr, style: TextStyle(fontFamily: Luxe.serif, fontSize: 22, fontWeight: FontWeight.w700, color: cs.onSurface)),
        const SizedBox(height: 10),
        Obx(
          () => ProofUploadTile(
            file: controller.newProofImage.value,
            onTap: controller.pickNewProofImage,
            onRemove: () => controller.newProofImage.value = null,
          ),
        ),
        const SizedBox(height: 14),
        LuxeField(label: 'Transaction reference (optional)'.tr, controller: controller.referenceController, textInputAction: TextInputAction.next),
        const SizedBox(height: 12),
        LuxeField(label: 'Sender name (optional)'.tr, controller: controller.senderNameController, textInputAction: TextInputAction.done),
        const SizedBox(height: 16),
        Obx(
          () => LuxeButton(
            label: (controller.isReuploading.value ? 'Submitting...' : 'Re-upload Proof').tr,
            loading: controller.isReuploading.value,
            onPressed: controller.isReuploading.value ? null : controller.reupload,
          ),
        ),
        const SizedBox(height: 10),
        LuxeButton(label: 'Continue Shopping'.tr, style: LuxeButtonStyle.ghost, onPressed: () => Get.offAllNamed(Routes.mainHome)),
      ],
    );
  }
}
