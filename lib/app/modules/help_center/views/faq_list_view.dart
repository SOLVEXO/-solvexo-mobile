import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/help_center_controller.dart';
import '../widgets/faq_category_chips.dart';
import '../widgets/faq_status_list.dart';
import '../widgets/search_bar.dart';

class FAQListView extends StatelessWidget {
  const FAQListView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.find<FaqController>();
    return Scaffold(
      appBar: CustomAppBarTwo(title: 'FAQ'.tr),
      body: Column(
        children: [
          const SizedBox(height: 4),
          HelpSearchBar(),
          const SizedBox(height: 10),
          const FaqCategoryChips(),
          Expanded(
            child: FaqStatusList(
              onTapFaq: (faq) => Get.toNamed(Routes.faqDetailView, arguments: faq),
              footer: const ContactSupportCard(),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Still need help?" card (Luxe): a raised surface with a gold CTA.
class ContactSupportCard extends StatelessWidget {
  const ContactSupportCard({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: LuxeSurface(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Still need help?'.tr, style: TextStyle(fontFamily: Luxe.serif, fontSize: 17, fontWeight: FontWeight.w600, color: cs.onSurface)),
            const SizedBox(height: 6),
            Text("Can't find what you're looking for? Our support team is happy to help.".tr, style: TextStyle(fontSize: 14, height: 1.4, color: cs.onSurfaceVariant)),
            const SizedBox(height: 14),
            LuxeButton(label: 'Contact Support'.tr, icon: Icons.chat_bubble_outline_rounded, onPressed: () => Get.toNamed(Routes.contactUsView)),
          ],
        ),
      ),
    );
  }
}
