import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/modules/seller/utils/plan_lapse.dart';
import 'package:book_store_app/app/modules/seller/widgets/screen_states.dart';
import 'package:book_store_app/app/modules/seller_plan_expired/controllers/seller_plan_expired_controller.dart';
import 'package:book_store_app/config/app_config.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Seller panel: English only.
class SellerPlanExpiredView extends GetView<SellerPlanExpiredController> {
  const SellerPlanExpiredView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBarTwo(title: 'Plan & listings'),
      body: SafeArea(
        child: Obx(() {
          switch (controller.load.value) {
            case PlanExpiredLoad.loading:
              return const ListSkeleton(rows: 3, rowHeight: 110);
            case PlanExpiredLoad.error:
              return ErrorRetry(message: 'Could not check your plan. Check your connection and try again.', onRetry: controller.refreshState);
            case PlanExpiredLoad.ready:
              if (!controller.lapsed) {
                // Empty state: nothing has lapsed (e.g. a plan was chosen).
                return _Message(
                  icon: Icons.verified_rounded,
                  tint: const Color(0xFF17A07A),
                  title: 'Your plan is active',
                  body: controller.planName.value == null
                      ? 'You can add and publish products.'
                      : '${controller.planName.value}: you can add and publish products.',
                  actions: [LuxeButton(label: 'Go to dashboard', height: 52, onPressed: controller.continueToDashboard)],
                );
              }
              final status = controller.status.value;
              return _Message(
                icon: Icons.pause_circle_outline_rounded,
                tint: const Color(0xFFDE4560),
                title: PlanLapse.title(status),
                body: '${PlanLapse.message(status)}\n\nYou cannot add or publish products while the plan is not active. You can still see and ship your existing orders.',
                actions: [
                  if (AppFeatures.digitalPurchases) ...[
                    LuxeButton(key: const Key('choosePlan'), label: 'Choose a plan', height: 52, onPressed: controller.choosePlan),
                    const SizedBox(height: 12),
                  ],
                  LuxeButton(
                    key: const Key('switchBuyer'),
                    label: controller.hasBuyerAccount.value ? 'Switch to my buyer account' : 'Create a buyer account',
                    style: LuxeButtonStyle.ghost,
                    height: 52,
                    loading: controller.switching.value,
                    onPressed: controller.switching.value ? null : controller.switchOrCreateBuyer,
                  ),
                  const SizedBox(height: 12),
                  LuxeButton(key: const Key('continueViewOnly'), label: 'Continue to dashboard', style: LuxeButtonStyle.ghost, height: 48, onPressed: controller.continueToDashboard),
                  const SizedBox(height: 6),
                  Center(child: Text('View only', style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant))),
                ],
              );
          }
        }),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.title, required this.body, required this.actions, required this.tint});

  final IconData icon;
  final Color tint;
  final String title;
  final String body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      children: [
        Center(
          child: Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(color: tint.withValues(alpha: .12), borderRadius: BorderRadius.circular(28)),
            child: Icon(icon, size: 40, color: tint),
          ),
        ),
        const SizedBox(height: 20),
        Text(title, textAlign: TextAlign.center, style: TextStyle(fontFamily: Luxe.serif, fontSize: 24, fontWeight: FontWeight.w600, color: cs.onSurface)),
        const SizedBox(height: 12),
        Text(body, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, height: 1.5, color: cs.onSurfaceVariant)),
        const SizedBox(height: 28),
        ...actions,
      ],
    );
  }
}
