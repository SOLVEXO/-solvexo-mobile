import 'package:book_store_app/app/components/custom_refresh_wrapper.dart';
import 'package:book_store_app/app/components/shimmer/shimmer_profile_details.dart';
import 'package:book_store_app/app/components/shimmer/shimmer_user_greeting.dart';
import 'package:book_store_app/app/modules/profile/controllers/profile_controller.dart';
import 'package:book_store_app/app/modules/profile/widgets/profile_hero.dart';
import 'package:book_store_app/app/modules/profile/widgets/profile_stats_strip.dart';
import 'package:book_store_app/app/modules/settings/widgets/settings_section_widget.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/base/base_view.dart';
import 'package:book_store_app/core/theme/base_spacing.dart';
import 'package:book_store_app/app/bottom_bar/widget/app_nav_bar.dart';
import 'package:book_store_app/utils/dimens.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfileView extends BaseView<ProfileController> {
  const ProfileView({super.key});

  // `ProfileView` is embedded directly as a bottom-nav tab, not only
  // reached via `Routes.profileView`'s `ProfileBinding` — self-registering
  // keeps it working either way, matching the original
  // `Get.put(ProfileController())` field-initializer behaviour.
  @override
  ProfileController get controller {
    if (!Get.isRegistered<ProfileController>()) {
      Get.put(ProfileController(), permanent: true);
    }
    return Get.find<ProfileController>();
  }

  // Theme background (ivory in light mode).
  @override
  Color? get backgroundColor => null;

  // `BaseView`'s default `SafeArea` reserves bottom padding matching the
  // floating bottom-nav bar's full height, leaving an empty painted strip
  // behind the bar instead of real scrolled content. Bottom safe area is
  // handled manually below instead, same as HomeView.
  @override
  bool get useSafeArea => false;

  @override
  Widget buildBody(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Obx(() {
        if (controller.isLoading.value) return const _LoadingBody();

        return CustomRefreshWrapper(
          onRefresh: controller.refreshProfile,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                const SizedBox(height: 8),
                ProfileHero(controller: controller),
                const SizedBox(height: 16),
                if (controller.isLoggedIn) ...[
                  ProfileStatsStrip(controller: controller),
                  const SizedBox(height: 24),
                ],
                ...controller.sections.map(
                  (s) => Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: SettingsSectionWidget(section: s),
                  ),
                ),
                SizedBox(height: AppNavBar.bottomInset(context)),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _LoadingBody extends StatelessWidget {
  const _LoadingBody();

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        children: [
          Container(
            height: topPad + 200,
            decoration: const BoxDecoration(gradient: Luxe.heroGradient),
          ),
          Padding(
            padding: const EdgeInsets.all(AppDimen.allPadding),
            child: Column(
              children: [
                SizedBox(height: BaseSpacing.xs),
                ShimmerUserGreeting(),
                SizedBox(height: BaseSpacing.md),
                ShimmerProfileDetails(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
