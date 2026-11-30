import 'package:book_store_app/app/components/common_image_view.dart';
import 'package:book_store_app/app/modules/seller_store_profile/controllers/seller_store_profile_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StoreEditLogoSection extends StatelessWidget {
  final SellerStoreProfileController c;
  const StoreEditLogoSection({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return LuxeSurface(
      padding: const EdgeInsets.all(16),
      child: Obx(() {
        final hasFile = c.logoFile.value != null;
        final logoUrl = c.store.value?.logo ?? '';
        final has = hasFile || logoUrl.isNotEmpty;
        return Row(
          children: [
            Semantics(
              button: true,
              label: has ? 'Change logo' : 'Upload logo',
              child: GestureDetector(
                onTap: c.pickLogo,
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: Luxe.gold.withValues(alpha: .08),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Luxe.gold.withValues(alpha: .6)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: has
                      ? CommonImageView(
                          file: hasFile ? c.logoFile.value : null,
                          url: hasFile ? null : logoUrl,
                          fit: BoxFit.cover,
                          width: 72,
                          height: 72,
                        )
                      : const Icon(
                          Icons.camera_alt_outlined,
                          size: 26,
                          color: Luxe.goldDeep,
                        ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Store logo',
                    style: TextStyle(
                      fontFamily: Luxe.serif,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'PNG or JPG · min 200×200px',
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: c.pickLogo,
                    behavior: HitTestBehavior.opaque,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 44),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          has ? 'Change photo' : 'Upload photo',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Luxe.goldDeep,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
