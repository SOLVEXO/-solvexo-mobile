import 'package:book_store_app/app/components/common_image_view.dart';
import 'package:book_store_app/app/modules/seller_store_profile/controllers/seller_store_profile_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StoreEditCoverSection extends StatelessWidget {
  final SellerStoreProfileController c;
  const StoreEditCoverSection({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return LuxeSurface(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Cover image',
            style: TextStyle(
              fontFamily: Luxe.serif,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Shown at the top of your store profile · 1200×400px',
            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 10),
          Obx(() {
            final hasFile = c.coverFile.value != null;
            final coverUrl = c.store.value?.coverImage ?? '';
            final has = hasFile || coverUrl.isNotEmpty;
            return Semantics(
              button: true,
              label: has ? 'Change cover image' : 'Upload cover image',
              child: GestureDetector(
                onTap: c.pickCoverImage,
                child: Container(
                  width: double.infinity,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Luxe.gold.withValues(alpha: .08),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Luxe.gold.withValues(alpha: .6)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  alignment: Alignment.center,
                  child: has
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            CommonImageView(
                              file: hasFile ? c.coverFile.value : null,
                              url: hasFile ? null : coverUrl,
                              fit: BoxFit.cover,
                            ),
                            Positioned(
                              right: 8,
                              bottom: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: .6),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'Change',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      : const Icon(
                          Icons.add_photo_alternate_outlined,
                          size: 28,
                          color: Luxe.goldDeep,
                        ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
