import 'package:book_store_app/app/modules/ai_studio/ai_tool_meta.dart';
import 'package:book_store_app/app/modules/ai_studio/controllers/listing_writer_controller.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/ai_form_widgets.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/ai_luxe_widgets.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/simple_picker_sheet.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ListingWriterView extends GetView<ListingWriterController> {
  const ListingWriterView({super.key});

  @override
  Widget build(BuildContext context) {
    return AiToolPage(
      meta: AiToolMeta.listingWriter,
      state: controller,
      onGenerate: controller.generate,
      skeletonLabel: 'Writing your listing…',
      emptyText: 'Your title, description and tags will appear here.',
      form: [
        const AiFieldLabel('Product Type'),
        SellerInput(controller: controller.productTypeCtrl, hintText: 'e.g. Wireless Headphones'),
        const SizedBox(height: 16),
        const AiFieldLabel('Keywords (comma separated)'),
        SellerInput(controller: controller.keywordsCtrl, hintText: 'e.g. noise cancelling, bluetooth, travel', maxLines: 2),
        const SizedBox(height: 16),
        const AiFieldLabel('Tone'),
        Obx(() => ChoiceChipGroup<String>(
              options: ListingWriterController.tones,
              selected: controller.tone.value,
              labelBuilder: (t) => t[0].toUpperCase() + t.substring(1),
              onSelected: (t) => controller.tone.value = t,
            )),
        const SizedBox(height: 16),
        const AiFieldLabel('Attach to a product (optional)'),
        Obx(() => AiPickerTile(
              placeholder: 'Not attached to a product',
              value: controller.selectedProduct.value?['name'] as String?,
              onClear: controller.clearProduct,
              onTap: () async {
                final picked = await SimplePickerSheet.show<Map<String, dynamic>>(
                  context,
                  title: 'Select a product',
                  items: controller.products,
                  itemLabel: (p) => (p['name'] ?? '').toString(),
                );
                if (picked != null) controller.pickProduct(picked);
              },
            )),
      ],
      resultBuilder: () {
        final result = controller.result.value;
        if (result == null) return null;
        return AiResultSection(
          toolType: 'listing_writer',
          output: result.output,
          creditsCharged: result.creditsCharged,
          isGenerating: controller.isGenerating.value,
          accepted: controller.accepted.value,
          isAccepting: controller.isAccepting.value,
          onRegenerate: controller.regenerate,
          onUse: () => controller.accept(applyToProduct: controller.selectedProduct.value != null),
        );
      },
    );
  }
}
