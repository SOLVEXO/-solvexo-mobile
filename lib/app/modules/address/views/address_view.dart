import 'package:book_store_app/app/base_view/base_view_screen.dart';
import 'package:book_store_app/app/components/custom_confirm_dialog.dart';
import 'package:book_store_app/app/components/custom_refresh_wrapper.dart';
import 'package:book_store_app/app/components/shimmer/shimmer_effect.dart';
import 'package:book_store_app/app/modules/address/controllers/address_controller.dart';
import 'package:book_store_app/app/modules/address/models/address_model.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Saved addresses: one raised card each (default marked), edit / delete /
/// make-default actions, and a gold Add button. Same controller as before.
class AddressView extends StatelessWidget {
  AddressView({super.key});

  final controller = Get.put(AddressController());

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        _screen(context),
        // Brief overlay while re-fetching the latest copy of an address by
        // id before opening the edit form (see `AddressController.startEditing`).
        Obx(
          () => controller.isFetchingForEdit.value
              ? Container(
                  color: Colors.black.withValues(alpha: .15),
                  alignment: Alignment.center,
                  child: const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(Luxe.gold)),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  void _add() {
    controller.clearForm();
    Get.toNamed(Routes.addAddressView);
  }

  Widget _screen(BuildContext context) {
    return BaseViewScreen(
      resizeToAvoidBottomInset: true,
      screenName: 'Address',
      showCustomAppBar: true,
      horizontalPadding: false,
      verticalPadding: false,
      customBottomBar: Obx(
        () => controller.addresses.isEmpty
            ? const SizedBox.shrink()
            : Padding(
                padding: EdgeInsetsDirectional.fromSTEB(20, 8, 20, MediaQuery.of(context).padding.bottom + 12),
                child: LuxeButton(label: 'Add'.tr, icon: Icons.add_rounded, onPressed: _add),
              ),
      ),
      child: CustomRefreshWrapper(
        onRefresh: () => controller.refreshaddress(),
        child: Obx(() {
          if (controller.loading.value) return const ShimmerEffect(itemCount: 2);
          if (controller.addresses.isEmpty) return _emptyState(context);
          final list = controller.addresses.toList();
          return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()),
            padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 24),
            itemCount: list.length,
            itemBuilder: (itemContext, i) => LuxeRise(order: i > 4 ? 4 : i, child: _addressCard(itemContext, list[i])),
          );
        }),
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(gradient: Luxe.goldGradient, borderRadius: BorderRadius.circular(30), boxShadow: Luxe.shadowGold),
            child: const Icon(Icons.location_on_outlined, size: 44, color: Luxe.onGold),
          ),
          const SizedBox(height: 18),
          Text("You don't have shipping address".tr, textAlign: TextAlign.center, style: TextStyle(fontFamily: Luxe.serif, fontSize: 24, fontWeight: FontWeight.w700, color: cs.onSurface)),
          const SizedBox(height: 18),
          LuxeButton(label: 'Add Address'.tr, expand: false, onPressed: _add),
        ],
      ),
    );
  }

  Widget _addressCard(BuildContext context, AddressModel a) {
    final cs = Theme.of(context).colorScheme;
    Widget action(IconData icon, String label, VoidCallback onTap, {Color? color}) => Semantics(
          button: true,
          label: label,
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: SizedBox(width: 44, height: 44, child: Center(child: Icon(icon, size: 21, color: color ?? cs.onSurfaceVariant))),
          ),
        );
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 6, 14),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: a.isDefault ? Luxe.gold : cs.outlineVariant.withValues(alpha: .7), width: a.isDefault ? 1.8 : 1),
        boxShadow: a.isDefault ? Luxe.shadowSoft(false) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.location_on_rounded, size: 20, color: Luxe.goldDeep),
            const SizedBox(width: 6),
            Expanded(child: Text(a.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: cs.onSurface))),
            if (a.isDefault) LuxeBadge('Default'.tr, tone: LuxeTone.gold),
          ]),
          const SizedBox(height: 6),
          Text(a.recipientName, style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface)),
          const SizedBox(height: 2),
          Text('${a.addressLine1}, ${a.city}, ${a.state} ${a.zipCode}', style: TextStyle(fontSize: 13, height: 1.4, color: cs.onSurfaceVariant)),
          Text(a.phoneNumber, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
          const SizedBox(height: 2),
          Row(children: [
            if (!a.isDefault)
              TextButton(
                style: TextButton.styleFrom(minimumSize: const Size(44, 44), foregroundColor: Luxe.goldDeep),
                onPressed: () {
                  if (a.id != null) controller.setDefault(a.id!);
                },
                child: Text('Set as default address'.tr, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5)),
              ),
            const Spacer(),
            action(Icons.edit_outlined, 'Edit address'.tr, () async {
              await controller.startEditing(a);
              Get.toNamed(Routes.addAddressView);
            }),
            action(Icons.delete_outline_rounded, 'Delete address'.tr, () => _confirmDelete(context, a), color: const Color(0xFFDE4560)),
          ]),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, AddressModel a) {
    if (a.id == null) return;
    CustomConfirmDialog.show(
      context,
      title: 'Delete address?',
      message: 'This will permanently remove "${a.label}" from your saved addresses.',
      confirmLabel: 'Delete',
      confirmColor: const Color(0xFFDE4560),
      onConfirm: () => controller.deleteAddress(a.id!),
    );
  }
}
