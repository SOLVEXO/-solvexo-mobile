import 'package:book_store_app/app/components/buyer_states.dart';
import 'package:book_store_app/app/components/skeleton.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/help_center_controller.dart';
import '../models/faq_model.dart';
import 'faq_tile.dart';

/// Shared FAQ list body — loading skeleton / empty state / expandable cards —
/// used by both the Help Centre home and the "all topics" list.
class FaqStatusList extends StatelessWidget {
  final void Function(FaqModel faq) onTapFaq;
  final Widget? footer;
  final EdgeInsetsGeometry padding;
  const FaqStatusList({
    super.key,
    required this.onTapFaq,
    this.footer,
    this.padding = const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 28),
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FaqController>();
    return Obx(() {
      if (controller.isLoading.value && controller.filteredFaqs.isEmpty) {
        return ListView.builder(
          key: const Key('buyerSkeleton'),
          padding: padding,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 5,
          itemBuilder: (_, __) => const Padding(padding: EdgeInsets.only(bottom: 10), child: Skeleton(height: 64, width: double.infinity, cornerRadius: 22)),
        );
      }
      if (controller.filteredFaqs.isEmpty) {
        final q = controller.searchQuery.value;
        return BuyerEmpty(
          icon: Icons.help_outline_rounded,
          title: q.isNotEmpty ? 'No matching FAQs'.tr : 'No FAQs available'.tr,
          body: q.isNotEmpty ? '${"We couldn't find anything for".tr} "$q". ${"Try a different search.".tr}' : 'Check back soon — help articles will appear here.'.tr,
        );
      }
      return ListView.builder(
        padding: padding,
        itemCount: controller.filteredFaqs.length + (footer != null ? 1 : 0),
        itemBuilder: (_, i) {
          if (i == controller.filteredFaqs.length) return footer!;
          final faq = controller.filteredFaqs[i];
          return FaqTile(faq: faq, onTap: () => onTapFaq(faq));
        },
      );
    });
  }
}
