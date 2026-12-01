import 'package:book_store_app/app/components/common_image_view.dart';
import 'package:book_store_app/app/modules/ai_studio/ai_tool_meta.dart';
import 'package:book_store_app/app/modules/ai_studio/ai_format.dart';
import 'package:book_store_app/app/modules/ai_studio/controllers/image_enhancer_controller.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/ai_form_widgets.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/ai_luxe_widgets.dart';
import 'package:book_store_app/app/modules/seller/widgets/seller_sheet.dart';
import 'package:book_store_app/app/services/device_camera.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class ImageEnhancerView extends GetView<ImageEnhancerController> {
  const ImageEnhancerView({super.key});

  void _showSourceSheet() {
    showSellerSheet<void>(
      SellerSheetFrame(
        title: 'Choose a photo',
        children: [
          LuxeSurface(
            child: Column(
              children: [
                LuxeListItem(
                  key: const Key('aiPickGallery'),
                  title: 'Choose from gallery',
                  leading: const Icon(Icons.photo_library_outlined, color: Luxe.goldDeep),
                  onTap: () {
                    Get.back();
                    controller.pickImage(ImageSource.gallery);
                  },
                ),
                if (DeviceCamera.available) ...[
                  Divider(height: 1, color: Get.theme.colorScheme.outlineVariant),
                  LuxeListItem(
                    title: 'Take a photo',
                    leading: const Icon(Icons.photo_camera_outlined, color: Luxe.goldDeep),
                    onTap: () {
                      Get.back();
                      controller.pickImage(ImageSource.camera);
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AiToolPage(
      meta: AiToolMeta.imageEnhancer,
      state: controller,
      onGenerate: controller.generate,
      skeletonLabel: 'Starting the enhancement…',
      emptyText: 'Your before and after photos will appear here.',
      generateEnabled: () => controller.uploadedImageUrl.value.isNotEmpty,
      form: [
        const AiFieldLabel('Product Photo'),
        GestureDetector(
          key: const Key('aiPhotoDrop'),
          onTap: _showSourceSheet,
          behavior: HitTestBehavior.opaque,
          child: Obx(() {
            final local = controller.localImage.value;
            return Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: cs.outlineVariant),
              ),
              clipBehavior: Clip.antiAlias,
              child: local == null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const AiToolIcon(Icons.add_photo_alternate_outlined, size: 52),
                        const SizedBox(height: 10),
                        Text('Choose a photo', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface)),
                        const SizedBox(height: 2),
                        Text('JPG or PNG', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                      ],
                    )
                  : Stack(
                      fit: StackFit.expand,
                      children: [
                        CommonImageView(file: local, fit: BoxFit.cover),
                        if (controller.isUploading.value)
                          Container(
                            color: Colors.black45,
                            child: const Center(child: CircularProgressIndicator(color: Colors.white)),
                          ),
                      ],
                    ),
            );
          }),
        ),
        const SizedBox(height: 16),
        const AiFieldLabel('Enhancement Type'),
        Obx(() => ChoiceChipGroup<String>(
              options: ImageEnhancerController.enhancementTypes,
              selected: controller.enhancementType.value,
              labelBuilder: AiFormat.sentence,
              onSelected: (t) => controller.enhancementType.value = t,
            )),
      ],
      resultBuilder: () {
        final job = controller.job.value;
        if (job == null) return null;
        if (job.isProcessing) {
          return const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AiGeneratingCard(label: 'Enhancing your photo…'),
              SizedBox(height: 12),
              SellerNoteCard(
                text: 'This can take a minute. If you leave, the result is saved in History when it is ready.',
                icon: Icons.schedule_rounded,
              ),
            ],
          );
        }
        if (job.isFailed) {
          return AiErrorCard(
            title: 'Enhancement failed',
            message: job.errorMessage ?? 'Enhancement failed. Credits were not charged.',
            onRetry: controller.generate,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AiBeforeAfter(beforeUrl: job.originalImageUrl, afterUrl: job.enhancedImageUrl),
            if (job.note != null && job.note!.isNotEmpty) ...[
              const SizedBox(height: 12),
              SellerNoteCard(text: job.note!, icon: Icons.info_outline_rounded),
            ],
            const SizedBox(height: 14),
            controller.accepted.value
                ? const AiAcceptedBadge()
                : LuxeButton(
                    key: const Key('aiUse'),
                    label: 'Use This',
                    height: 48,
                    loading: controller.isAccepting.value,
                    onPressed: controller.accept,
                  ),
          ],
        );
      },
    );
  }
}
