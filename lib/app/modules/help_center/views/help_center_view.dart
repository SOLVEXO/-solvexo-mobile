import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/modules/help_center/controllers/help_center_controller.dart';
import 'package:book_store_app/app/modules/help_center/widgets/search_bar.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../widgets/faq_status_list.dart';

/// Help Centre (Luxe). Pattern: navy hero card + search + expandable cards.
class HelpCenterView extends StatelessWidget {
  HelpCenterView({super.key});
  final controller = Get.put(FaqController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarTwo(title: 'Help Centre'.tr),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 16),
            child: LuxeRise(
              child: LuxeHeroCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(gradient: Luxe.goldGradient, borderRadius: BorderRadius.circular(16)),
                      child: const Icon(Icons.help_outline_rounded, color: Luxe.onGold),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('How can we help?'.tr, style: const TextStyle(fontFamily: Luxe.serif, fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white)),
                          const SizedBox(height: 4),
                          Text("Search common questions or browse everything we've written down for you.".tr, style: const TextStyle(fontSize: 12, height: 1.4, color: Luxe.mutedOnDark)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          HelpSearchBar(),
          LuxeSectionHeader(
            'Related FAQs'.tr,
            action: 'View all topics'.tr,
            onAction: () => Get.toNamed(Routes.faqListView),
            padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 20, 10),
          ),
          Expanded(child: FaqStatusList(onTapFaq: (faq) => Get.toNamed(Routes.faqDetailView, arguments: faq))),
        ],
      ),
    );
  }
}
