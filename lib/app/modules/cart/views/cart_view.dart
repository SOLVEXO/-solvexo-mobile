import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/components/custom_refresh_wrapper.dart';
import 'package:book_store_app/app/components/recommended_product_list.dart';
import 'package:book_store_app/app/components/shimmer/shimmer_effect.dart';
import 'package:book_store_app/app/modules/cart/widgets/bottom_checkout_bar.dart';
import 'package:book_store_app/app/modules/cart/widgets/cart_item_widget.dart';
import 'package:book_store_app/app/modules/cart/widgets/empty_cart_text.dart';
import 'package:book_store_app/app/modules/cart/widgets/wishlist_icon_count.dart';
import 'package:book_store_app/app/modules/profile/controllers/profile_controller.dart';
import 'package:book_store_app/app/modules/profile/widgets/login_signup_card.dart';
import 'package:book_store_app/app/modules/cart/models/cart_response_model.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/core/base/base_view.dart';
import 'package:book_store_app/core/theme/base_spacing.dart';
import 'package:book_store_app/app/bottom_bar/widget/app_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/cart_controller.dart';

class CartView extends BaseView<CartController> {
  const CartView({super.key, this.inTab = false});

  /// True when embedded as the bottom-nav tab (the floating dock sits on top
  /// of it); a Cart pushed as its own route has no dock. Decided by the caller,
  /// not guessed from the navigator stack.
  final bool inTab;

  // `CartView` is embedded directly as a bottom-nav tab, not only reached
  // via `Routes.cartView`'s `CartBinding` — self-registering keeps it
  // working either way (it happened to be safe before only because
  // `BottomNavController` separately puts a `CartController` of its own).
  @override
  CartController get controller {
    if (!Get.isRegistered<CartController>()) Get.put(CartController());
    return Get.find<CartController>();
  }

  // Was unconditional `Get.put(ProfileController())` — same
  // singleton-replacement issue fixed elsewhere: this ran every time the
  // Cart tab was shown, wiping the shared ProfileController.
  ProfileController get _profileController {
    if (!Get.isRegistered<ProfileController>()) {
      Get.put(ProfileController(), permanent: true);
    }
    return Get.find<ProfileController>();
  }

  // Theme background (ivory in light mode).
  @override
  Color? get backgroundColor => null;

  // `BaseView`'s default `SafeArea` reserves bottom padding matching the
  // floating bottom-nav bar's full height, which would otherwise push the
  // checkout bar up behind the nav bar's overlap zone. Clearance is added
  // manually below (after `BottomCheckoutBar`) instead.
  @override
  bool get useSafeArea => false;

  // `MainView` (the bottom-nav shell) is only ever reached via
  // `Get.offAllNamed`, so when Cart is the active tab it sits at the root
  // of the nav stack and `canPop` is false. When opened via a cart icon
  // elsewhere (`Get.toNamed(Routes.cartView)`), it's pushed on top, so
  // `canPop` is true — that's the signal for showing a back button.
  @override
  PreferredSizeWidget buildAppBar(BuildContext context) => CustomAppBarTwo(
    title: "Cart",
    showLeading: Navigator.canPop(context),
    actions: [
      Obx(() => controller.cartItems.isEmpty
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Center(child: LuxeBadge('${controller.cartItems.length} ${(controller.cartItems.length == 1 ? 'item' : 'items').tr}')),
            )),
      WishlistIconCount(),
    ],
  );

  Future<void> _onLoggedIn() async {
    await _profileController.refreshProfile();
    await controller.refreshCart();
  }

  @override
  Widget buildBody(BuildContext context) {
    final profileController = _profileController;

    return SafeArea(
      bottom: false,
      child: Obx(() {
        if (controller.isLoading.value) {
          return ShimmerEffect(itemCount: 3);
        }
        if (controller.cartItems.isEmpty) {
          // Guests with an empty local cart get the same nudge + recommendations
          // as before; a guest with items in their cart falls through below to
          // see the actual cart (guest-allowed) with just a slim login nudge —
          // checkout itself is the protected action, not viewing the cart.
          if (profileController.user.isNull) {
            // Scaffold's body slot already gives this Column bounded height —
            // no extra ConstrainedBox/SingleChildScrollView wrapper needed
            // (that combination produces "RenderFlex... unbounded height
            // constraints" once an Expanded child is involved).
            return Column(
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: BaseSpacing.xl,
                        ),
                        child: LoginSignupCard(onLoggedIn: _onLoggedIn),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    BaseSpacing.xl,
                    0,
                    BaseSpacing.xl,
                    BaseSpacing.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Featured Items you may like'.tr, style: TextStyle(fontFamily: Luxe.serif, fontSize: 20, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface)),
                      RecommendedProductList(),
                    ],
                  ),
                ),
              ],
            );
          }
          return const EmptyCartText();
        }
        return CustomRefreshWrapper(
          onRefresh: controller.refreshCart,
          child: Column(
            children: [
              if (profileController.user.isNull)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    BaseSpacing.md,
                    BaseSpacing.sm,
                    BaseSpacing.md,
                    0,
                  ),
                  child: LoginSignupCard(onLoggedIn: _onLoggedIn),
                ),
              _selectAllRow(),
              Expanded(
                child: Scrollbar(
                  interactive: true,
                  thickness: 4,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()),
                    padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 16),
                    children: [
                      // Grouped by store ("Sold by").
                      for (final g in _groups(controller.cartItems)) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 12, bottom: 8),
                          child: Row(
                            children: [
                              Text('SOLD BY'.tr, style: const TextStyle(fontSize: 12, letterSpacing: 1.4, fontWeight: FontWeight.w600, color: Luxe.goldDeep)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(g.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface)),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: .7)),
                            boxShadow: Luxe.shadowSoft(false),
                          ),
                          child: Column(
                            children: [
                              for (var i = 0; i < g.items.length; i++) ...[
                                CartItemWidget(item: g.items[i]),
                                if (i < g.items.length - 1) Divider(height: 1, color: Theme.of(context).colorScheme.outlineVariant),
                              ],
                            ],
                          ),
                        ),
                      ],
                      if (controller.cartItems.length <= 2) ...[
                        const SizedBox(height: 24),
                        Text('Featured Items you may like'.tr,
                            style: TextStyle(fontFamily: Luxe.serif, fontSize: 20, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface)),
                        const SizedBox(height: 8),
                        RecommendedProductList(),
                      ],
                    ],
                  ),
                ),
              ),
              BottomCheckoutBar(),
              // Clear the floating dock only when Cart is the tab (a pushed Cart has none).
              SizedBox(height: inTab ? AppNavBar.bottomInset(context) : 0),
            ],
          ),
        );
      }),
    );
  }

  /// Cart lines grouped by store (store id, else seller name).
  List<_CartGroup> _groups(List<CartItem> items) {
    final map = <String, _CartGroup>{};
    for (final it in items) {
      final key = it.storeId ?? it.sellerName ?? '';
      final name = (it.sellerName?.isNotEmpty ?? false) ? it.sellerName! : 'Store'.tr;
      map.putIfAbsent(key, () => _CartGroup(name)).items.add(it);
    }
    return map.values.toList();
  }

  Widget _selectAllRow() {
    final selectAll = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Obx(
          () => SizedBox(
            width: 44,
            height: 44,
            child: Checkbox(
              activeColor: Luxe.gold,
              checkColor: Luxe.onGold,
              value: controller.selectAll.value,
              onChanged: (v) => controller.toggleSelectAll(v!),
            ),
          ),
        ),
        Text('Select All'.tr, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      ],
    );
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(44, 44), foregroundColor: Luxe.goldDeep),
          onPressed: () => controller.showWishListConformation(onRightButtonTap: () => controller.moveSelectedToWishlist()),
          child: Text('Move to Wishlist'.tr, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ),
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(44, 44), foregroundColor: const Color(0xFFDE4560)),
          onPressed: () {
            controller.showDeleteConfirmation(
              onLeftButtonTap: () => controller.showWishListConformation(),
              onRightButtonTap: () => controller.clearCart(),
            );
          },
          child: Text('Delete'.tr, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ),
      ],
    );
    // One row when it fits; at large text sizes / Urdu the actions wrap under.
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 0, 8, 0),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [selectAll, actions],
      ),
    );
  }
}

class _CartGroup {
  _CartGroup(this.name);
  final String name;
  final List<CartItem> items = [];
}
