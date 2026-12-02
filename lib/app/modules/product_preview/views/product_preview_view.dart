import 'package:book_store_app/app/modules/product_preview/controller/product_preview_controller.dart';
import 'package:book_store_app/app/modules/product_preview/widgets/preview_audio_player.dart';
import 'package:book_store_app/app/modules/product_preview/widgets/preview_image_view.dart';
import 'package:book_store_app/app/modules/product_preview/widgets/preview_pdf_pager.dart';
import 'package:book_store_app/app/modules/product_preview/widgets/preview_video_player.dart';
import 'package:book_store_app/app/modules/product_preview/widgets/product_preview_shimmer.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProductPreviewView extends StatelessWidget {
  ProductPreviewView({super.key});

  final controller = Get.put(ProductPreviewController());

  @override
  Widget build(BuildContext context) {
    // Media sits on the midnight Luxe backdrop (a viewer, not a page).
    return Scaffold(
      backgroundColor: Luxe.midnight,
      appBar: AppBar(
        backgroundColor: Luxe.midnight,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text('Preview'.tr, style: const TextStyle(fontFamily: Luxe.serif, fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white)),
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const ProductPreviewShimmer();
          }

          if (controller.hasError.value || controller.preview.value == null) {
            return _unavailable(withRetry: true);
          }

          final preview = controller.preview.value!;
          switch (preview.type) {
            case 'image':
              return PreviewImageView(url: preview.url ?? '');
            case 'pdf':
              return PreviewPdfPager(controller: controller, pages: preview.pages);
            case 'video':
              return PreviewVideoPlayer(controller: controller);
            case 'audio':
              return PreviewAudioPlayer(controller: controller, url: preview.url ?? '');
            default:
              return _unavailable(withRetry: false);
          }
        }),
      ),
    );
  }

  Widget _unavailable({required bool withRetry}) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .08), borderRadius: BorderRadius.circular(24)),
                child: const Icon(Icons.visibility_off_outlined, size: 32, color: Luxe.mutedOnDark),
              ),
              const SizedBox(height: 16),
              Text('Preview unavailable'.tr, style: const TextStyle(fontFamily: Luxe.serif, fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white)),
              if (withRetry) ...[
                const SizedBox(height: 18),
                LuxeButton(label: 'Try again'.tr, icon: Icons.refresh_rounded, expand: false, height: 46, onPressed: controller.fetchPreview),
              ],
            ],
          ),
        ),
      );
}
