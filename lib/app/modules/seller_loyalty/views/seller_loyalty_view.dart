import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/modules/seller_loyalty/controllers/seller_loyalty_controller.dart';
import 'package:book_store_app/app/modules/seller_loyalty/widgets/loyalty_members_tab.dart';
import 'package:book_store_app/app/modules/seller_loyalty/widgets/loyalty_overview_tab.dart';
import 'package:book_store_app/app/modules/seller_loyalty/widgets/loyalty_program_tab.dart';
import 'package:book_store_app/app/modules/seller_loyalty/widgets/loyalty_rewards_tab.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SellerLoyaltyView extends StatelessWidget {
  SellerLoyaltyView({super.key});

  final SellerLoyaltyController controller = Get.put(SellerLoyaltyController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBarTwo(title: 'Loyalty & Rewards'),
      body: Column(
        children: [
          _TabBar(controller: controller),
          Expanded(
            child: Obx(() {
              return switch (controller.tab.value) {
                LoyaltyTab.overview => LoyaltyOverviewTab(controller: controller),
                LoyaltyTab.program => LoyaltyProgramTab(controller: controller),
                LoyaltyTab.members => LoyaltyMembersTab(controller: controller),
                LoyaltyTab.rewards => LoyaltyRewardsTab(controller: controller),
              };
            }),
          ),
        ],
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  final SellerLoyaltyController controller;
  const _TabBar({required this.controller});

  static const _labels = {
    LoyaltyTab.overview: 'Overview',
    LoyaltyTab.program: 'Program',
    LoyaltyTab.members: 'Members',
    LoyaltyTab.rewards: 'Rewards',
  };

  @override
  Widget build(BuildContext context) {
    return Obx(() => SellerFilterChipRow<LoyaltyTab>(
          values: LoyaltyTab.values,
          selected: controller.tab.value,
          labelOf: (t) => _labels[t]!,
          onSelected: controller.changeTab,
        ));
  }
}
