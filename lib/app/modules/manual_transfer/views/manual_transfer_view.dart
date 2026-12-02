import 'package:book_store_app/app/base_view/base_view_screen.dart';
import 'package:book_store_app/app/modules/manual_transfer/controllers/manual_transfer_controller.dart';
import 'package:book_store_app/app/modules/manual_transfer/widgets/bank_detail_card.dart';
import 'package:book_store_app/app/modules/manual_transfer/widgets/proof_upload_tile.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/utils/money.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Buyer-facing Pakistan "pay into the platform's own bank account" flow —
/// shows the company account details, the approximate PKR amount to
/// transfer, and collects the buyer's proof (screenshot/receipt) plus an
/// optional transaction reference/sender name. Submitting places the
/// order(s) as `pending_verification` and hands off to the status screen.
class ManualTransferView extends StatelessWidget {
  ManualTransferView({super.key});

  final controller = Get.put(ManualTransferController());

  @override
  Widget build(BuildContext context) {
    return BaseViewScreen(
      resizeToAvoidBottomInset: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      screenName: "Bank Transfer",
      showCustomAppBar: true,
      customBottomBar: _BottomBar(controller: controller),
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 24),
        child: Obx(() {
          if (controller.isLoadingBankDetails.value) {
            return const _LoadingState();
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LuxeRise(child: _AmountToTransferCard(controller: controller)),
              const SizedBox(height: 16),
              LuxeRise(
                order: 1,
                child: BankDetailCard(details: controller.bankDetails.value, instructions: controller.bankDetails.value.instructions),
              ),
              const SizedBox(height: 22),
              _section(
                context,
                title: 'Payment Proof',
                child: Obx(
                  () => ProofUploadTile(
                    file: controller.proofImage.value,
                    onTap: controller.pickProofImage,
                    onRemove: () => controller.proofImage.value = null,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              LuxeField(label: 'Transaction Reference (optional)'.tr, controller: controller.referenceController, textInputAction: TextInputAction.next),
              const SizedBox(height: 12),
              LuxeField(label: 'Sender Name (optional)'.tr, controller: controller.senderNameController, textInputAction: TextInputAction.done),
            ],
          );
        }),
      ),
    );
  }

  Widget _section(BuildContext context, {required String title, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title.tr, style: TextStyle(fontFamily: Luxe.serif, fontSize: 17, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface)),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

/// The approximate PKR amount to transfer. Both figures come from the server
/// (approximateAmountPKR / totalAmountUSD); nothing is computed here.
class _AmountToTransferCard extends StatelessWidget {
  final ManualTransferController controller;
  const _AmountToTransferCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => SizedBox(
        width: double.infinity,
        child: LuxeHeroCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Amount to transfer'.tr, style: const TextStyle(color: Luxe.mutedOnDark, fontSize: 13)),
              const SizedBox(height: 4),
              Text(Money.format(controller.approximateAmountPKR, 'PKR'),
                  style: const TextStyle(fontFamily: Luxe.serif, fontSize: 22, height: 1.1, fontWeight: FontWeight.w600, color: Colors.white)),
              const SizedBox(height: 6),
              Text(
                '≈ ${Money.usd(controller.totalAmountUSD)} USD ${'at'.tr} ${controller.bankDetails.value.usdToPkrRate.toStringAsFixed(0)} PKR/USD — ${'the exact amount is confirmed when your order is verified.'.tr}',
                style: const TextStyle(color: Luxe.mutedOnDark, fontSize: 12, height: 1.45),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final ManualTransferController controller;
  const _BottomBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Obx(
      () => Container(
        padding: EdgeInsetsDirectional.fromSTEB(20, 12, 20, MediaQuery.of(context).padding.bottom + 12),
        decoration: BoxDecoration(
          color: cs.surface,
          border: Border(top: BorderSide(color: cs.outlineVariant)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .08), blurRadius: 24, offset: const Offset(0, -8))],
        ),
        child: LuxeButton(
          label: (controller.isSubmitting.value ? 'Submitting...' : "I've Made the Transfer").tr,
          loading: controller.isSubmitting.value,
          onPressed: controller.isSubmitting.value ? null : controller.submit,
        ),
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 80),
      child: Center(child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Luxe.gold))),
    );
  }
}
