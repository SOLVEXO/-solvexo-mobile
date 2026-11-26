import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/modules/help_center/views/faq_list_view.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import '../models/faq_model.dart';

class FAQDetailView extends StatelessWidget {
  const FAQDetailView({super.key});

  String _capitalize(String value) => value.isEmpty ? value : '${value[0].toUpperCase()}${value.substring(1)}';

  @override
  Widget build(BuildContext context) {
    final FaqModel faq = Get.arguments;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: CustomAppBarTwo(
        title: 'FAQ'.tr,
        actions: [
          IconButton(
            tooltip: 'Share'.tr,
            style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
            onPressed: () => SharePlus.instance.share(ShareParams(text: '${faq.question}\n\n${faq.answer}')),
            icon: Icon(Icons.ios_share_rounded, size: 22, color: cs.onSurface),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (faq.category.isNotEmpty) LuxeBadge(_capitalize(faq.category).tr),
            const SizedBox(height: 14),
            LuxeSurface(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(faq.question, style: TextStyle(fontFamily: Luxe.serif, fontSize: 22, height: 1.25, fontWeight: FontWeight.w600, color: cs.onSurface)),
                  const SizedBox(height: 14),
                  Divider(height: 1, color: cs.outlineVariant),
                  const SizedBox(height: 14),
                  Text(faq.answer, style: TextStyle(fontSize: 14, height: 1.55, color: cs.onSurface)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const ContactSupportCard(),
          ],
        ),
      ),
    );
  }
}
