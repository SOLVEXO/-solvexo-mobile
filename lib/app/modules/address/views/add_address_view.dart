import 'package:book_store_app/app/base_view/base_view_screen.dart';
import 'package:book_store_app/app/components/custom_app_snack_bar.dart';
import 'package:book_store_app/app/modules/address/controllers/address_controller.dart';
import 'package:book_store_app/app/modules/address/utils/address_rules.dart';
import 'package:book_store_app/app/modules/map_picker/models/picked_address_model.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Add / edit an address. Validation, province list and the map picker are
/// unchanged; only the look is new (Luxe fields, a gold Save button).
class AddAddressView extends StatelessWidget {
  AddAddressView({super.key});
  final controller = Get.find<AddressController>();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return BaseViewScreen(
      screenName: 'Add Address',
      showCustomAppBar: true,
      resizeToAvoidBottomInset: true,
      horizontalPadding: false,
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _picker(context, 'Label Address', controller.selectedLabel, onTap: () => controller.labelSheet(size)),
            const SizedBox(height: 14),
            _field(controller.nameCtrl, "Recipient's Name".tr, 'recipientName'),
            _field(controller.phoneCtrl, 'Mobile number'.tr, 'phoneNumber', keyboard: TextInputType.phone),
            LuxeButton(
              label: 'Pick location on map'.tr,
              icon: Icons.map_outlined,
              style: LuxeButtonStyle.ghost,
              height: 48,
              onPressed: _pickFromMap,
            ),
            const SizedBox(height: 14),
            _field(controller.addressCtrl1, 'Address'.tr, 'addressLine1', hint: 'House, street and area'.tr),
            _provinceField(context),
            _field(controller.cityCtrl, 'City'.tr, 'city'),
            _field(controller.zipCtrl, 'Postal code'.tr, 'zipCode', keyboard: TextInputType.number, hint: '5-digit postal code'.tr),
            _field(controller.countryCtrl, 'Country (optional)'.tr, 'country', hint: 'Country code e.g. PK, US'),
            Obx(
              () => InkWell(
                onTap: () => controller.makeDefault.value = !controller.makeDefault.value,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(children: [
                    Checkbox(
                      value: controller.makeDefault.value,
                      activeColor: Luxe.gold,
                      checkColor: Luxe.onGold,
                      onChanged: (v) => controller.makeDefault.value = v ?? false,
                    ),
                    Expanded(child: Text('Make this as default address'.tr, style: TextStyle(fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface))),
                  ]),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Obx(
              () => LuxeButton(
                label: (controller.isSaving.value ? 'Loading...' : 'Add Address').tr,
                trailing: Icons.chevron_right_rounded,
                loading: controller.isSaving.value,
                onPressed: controller.isSaving.value ? null : controller.saveAddress,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickFromMap() async {
    final result = await Get.toNamed(Routes.mapPickerView);
    if (result is PickedAddress) {
      controller.applyPickedAddress(result);
      if (!result.hasUsableDetail) {
        CustomAppSnackbar.warning('Location pinned, but please double-check city/state — they could not be detected automatically.');
      }
    }
  }

  /// A Luxe text field whose error is the server/validator message for [field].
  Widget _field(TextEditingController ctrl, String label, String field, {TextInputType? keyboard, String? hint}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Obx(() => LuxeField(
            label: label,
            controller: ctrl,
            keyboardType: keyboard,
            errorText: controller.fieldErrors[field],
            onChanged: (_) => controller.fieldErrors.remove(field),
          )),
    );
  }

  /// Province: one of the exact names the API accepts.
  Widget _provinceField(BuildContext context) {
    return Obx(() {
      final cs = Theme.of(context).colorScheme;
      final error = controller.fieldErrors['state'];
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          InkWell(
            key: const Key('provinceField'),
            borderRadius: BorderRadius.circular(17),
            onTap: _pickProvince,
            child: Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: error != null ? cs.error : cs.outlineVariant),
              ),
              child: Row(children: [
                Expanded(
                  child: Text(
                    controller.province.value.isEmpty ? 'Select province'.tr : controller.province.value,
                    style: TextStyle(fontWeight: FontWeight.w600, color: controller.province.value.isEmpty ? cs.onSurfaceVariant : cs.onSurface),
                  ),
                ),
                Icon(Icons.expand_more_rounded, color: cs.onSurfaceVariant),
              ]),
            ),
          ),
          if (error != null) Padding(padding: const EdgeInsets.only(top: 4, left: 4), child: Text(error, style: TextStyle(color: cs.error, fontSize: 12))),
        ]),
      );
    });
  }

  Future<void> _pickProvince() async {
    final picked = await Get.bottomSheet<String>(
      Container(
        decoration: BoxDecoration(color: Get.theme.colorScheme.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(28))),
        child: SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 44, height: 5, margin: const EdgeInsets.symmetric(vertical: 12), decoration: BoxDecoration(color: Get.theme.colorScheme.outlineVariant, borderRadius: BorderRadius.circular(9))),
            for (final p in AddressRules.provinces)
              ListTile(
                key: Key('province_$p'),
                minTileHeight: 52,
                title: Text(p, style: const TextStyle(fontWeight: FontWeight.w600)),
                trailing: controller.province.value == p ? const Icon(Icons.check_circle_rounded, color: Luxe.gold) : null,
                onTap: () => Get.back(result: p),
              ),
            const SizedBox(height: 8),
          ]),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
    if (picked != null) controller.setProvince(picked);
  }

  Widget _picker(BuildContext context, String title, RxString value, {VoidCallback? onTap}) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: '${title.tr}: ${value.value}',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(17), border: Border.all(color: cs.outlineVariant)),
          child: Row(children: [
            Expanded(
              child: Obx(() => Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                    Text(title.tr, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: .6, color: Luxe.goldDeep)),
                    Text(value.value, style: TextStyle(fontWeight: FontWeight.w600, color: cs.onSurface)),
                  ])),
            ),
            Icon(Icons.expand_more_rounded, color: cs.onSurfaceVariant),
          ]),
        ),
      ),
    );
  }
}
