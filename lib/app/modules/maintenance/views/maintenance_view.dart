import 'package:book_store_app/app/services/maintenance_service.dart';
import 'package:book_store_app/core/design/edudeen_logo.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/core/theme/base_spacing.dart';
import 'package:book_store_app/utils/app_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Full-screen page shown while maintenance covers `all` or `buyer`.
/// It is drawn over the navigator (see [MaintenanceGate]) so the user's place
/// in the app is kept and comes back when maintenance ends.
class MaintenanceView extends StatelessWidget {
  const MaintenanceView({super.key, required this.state});

  final MaintenanceState state;

  @override
  Widget build(BuildContext context) {
    final ends = state.endsAt;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Material(
        color: Luxe.midnight,
        child: LuxeNightBackdrop(
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(BaseSpacing.xl),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const LuxeRise(child: EdudeenLogoTile(size: 96, radius: 30)),
                      const SizedBox(height: BaseSpacing.lg),
                      LuxeRise(
                        order: 1,
                        child: Text(
                          state.title?.isNotEmpty == true ? state.title! : 'We’ll be right back'.tr,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontFamily: Luxe.serif, fontSize: 22, height: 1.2, fontWeight: FontWeight.w600, color: Colors.white),
                        ),
                      ),
                      const SizedBox(height: BaseSpacing.sm),
                      LuxeRise(
                        order: 1,
                        child: Text(
                          state.message?.isNotEmpty == true
                              ? state.message!
                              : 'Edudeen is being updated. Please check back shortly.'.tr,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Luxe.mutedOnDark, fontSize: 15, height: 1.5),
                        ),
                      ),
                      if (ends != null) ...[
                        const SizedBox(height: BaseSpacing.md),
                        LuxeRise(
                          order: 2,
                          child: LuxeBadge(
                            '${'Expected back'.tr}: ${AppFormat.date('d MMM, h:mm a', ends)}',
                            dark: true,
                            icon: Icons.schedule_rounded,
                          ),
                        ),
                      ],
                      const SizedBox(height: BaseSpacing.xl),
                      LuxeRise(
                        order: 3,
                        child: LuxeButton(
                          label: 'Try again'.tr,
                          icon: Icons.refresh_rounded,
                          expand: false,
                          onPressed: MaintenanceService.to.check,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Wraps the navigator: full page for app-wide maintenance, a slim banner for
/// a scheduled window or a single feature, nothing otherwise.
class MaintenanceGate extends StatelessWidget {
  const MaintenanceGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final s = MaintenanceService.to.state.value;
      if (s.blocksBuyerApp) {
        return Stack(children: [child, Positioned.fill(child: MaintenanceView(state: s))]);
      }
      if (!s.enabled) return child;
      final text = s.isScheduled
          ? '${'Scheduled maintenance'.tr}: ${AppFormat.date('d MMM, h:mm a', s.startsAt!)}'
          : (s.message?.isNotEmpty == true
              ? s.message!
              : 'Some features are being updated.'.tr);
      return Column(
        children: [
          Material(
            color: Theme.of(context).colorScheme.tertiaryContainer,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: BaseSpacing.md, vertical: BaseSpacing.sm),
                child: Row(
                  children: [
                    Icon(Icons.info_outline_rounded,
                        size: 18,
                        color: Theme.of(context).colorScheme.onTertiaryContainer),
                    const SizedBox(width: BaseSpacing.sm),
                    Expanded(
                      child: Text(
                        text,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onTertiaryContainer,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: child,
            ),
          ),
        ],
      );
    });
  }
}
