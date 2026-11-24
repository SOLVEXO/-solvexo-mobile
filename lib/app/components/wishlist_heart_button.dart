import 'package:book_store_app/app/components/svg_icon.dart';
import 'package:book_store_app/app/modules/home/controllers/home_controller.dart';
import 'package:book_store_app/config/resources/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Shared wishlist heart toggle — the notched-corner button sitting inside
/// an image box's top-right notch. Used on both `ProductCard` (grid/list)
/// and `ProductDetailsView`'s hero gallery, which previously each carried
/// their own copy-pasted version of this button.
class WishlistHeartButton extends StatelessWidget {
  final String productId;
  final String variantId;
  final double size;

  const WishlistHeartButton({
    super.key,
    required this.productId,
    required this.variantId,
    this.size = 28,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>();
    final cs = Theme.of(context).colorScheme;
    return Obx(() {
      final fav = controller.isFavourite(productId);
      // 44 px tap target around a 34 px glass circle.
      return Semantics(
        button: true,
        toggled: fav,
        label: 'Wishlist',
        child: GestureDetector(
          onTap: () => controller.addorRemoveWishList(productId, variantId),
          behavior: HitTestBehavior.opaque,
          child: SizedBox(
            width: size + 10,
            height: size + 10,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: size + 6,
                height: size + 6,
                decoration: BoxDecoration(
                  color: cs.surface.withValues(alpha: .9),
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .18), blurRadius: 8, offset: const Offset(0, 3))],
                ),
                alignment: Alignment.center,
                child: AnimatedScale(
                  scale: fav ? 1.12 : 1,
                  duration: const Duration(milliseconds: 250),
                  child: SvgIcon(
                    assetName: fav ? AppIcons.heartFill : AppIcons.heartIcon,
                    size: (size + 6) * .48,
                    color: fav ? const Color(0xFFDE4560) : cs.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
