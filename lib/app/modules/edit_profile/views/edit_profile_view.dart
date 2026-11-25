import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/components/custom_icon_button.dart';
import 'package:book_store_app/app/modules/edit_profile/widgets/update_profile_image.dart';
import 'package:book_store_app/app/modules/map_picker/models/picked_address_model.dart';
import 'package:book_store_app/app/modules/profile/controllers/profile_controller.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/config/resources/app_icons.dart';
import 'package:book_store_app/utils/field_validation_util.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EditProfileView extends StatelessWidget {
  const EditProfileView({super.key});
  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ProfileController>()) {
      Get.put(ProfileController(), permanent: true);
    }
    final controller = Get.find<ProfileController>();
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      // Theme background (ivory in light mode).
      appBar: CustomAppBarTwo(title: "Edit Profile".tr),
      body: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LuxeRise(
              child: LuxeHeroCard(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                  children: [
                    Center(child: UpdateProfileImage()),
                    const SizedBox(height: 10),
                    Text('Change Profile'.tr, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white)),
                  ],
                ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Form(
              key: controller.profileFormKey,
              child: Column(
                children: [
                  LuxeField(label: 'Full Name'.tr, controller: controller.nameController, validator: controller.validateName),
                  const SizedBox(height: 12),
                  // Login email is read-only: the backend refuses a change
                  // here ("Email cannot be changed from here. Contact
                  // support…"), and there is no change-email endpoint.
                  LuxeField(
                    label: 'Email'.tr,
                    controller: controller.emailController,
                    enabled: false,
                    keyboardType: TextInputType.emailAddress,
                    suffix: const Icon(Icons.lock_outline_rounded, size: 18),
                  ),
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(4, 6, 4, 0),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text('To change your login email, contact support.'.tr, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  LuxeField(label: 'Phone Number'.tr, controller: controller.phoneController, validator: controller.validatePhone, keyboardType: TextInputType.phone),
                  const SizedBox(height: 12),
                  LuxeField(
                    label: 'Address'.tr,
                    controller: controller.addressController,
                    maxLines: 4,
                    keyboardType: TextInputType.multiline,
                    validator: (val) => FieldValidationUtil.validateValue(val!, 'address'.tr),
                    suffix: CustomIconButton(
                      semanticLabel: 'Pick on map'.tr,
                      isPadding: true,
                      assetName: AppIcons.mapsIcon,
                      onPressed: () async {
                        final result = await Get.toNamed(Routes.mapPickerView);
                        if (result is PickedAddress) {
                          controller.addressController.text = result.formattedAddress;
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            LuxeSurface(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Preferred Currency'.tr, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: cs.onSurface)),
                  const SizedBox(height: 4),
                  Text('Used to price your checkouts.'.tr, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                  const SizedBox(height: 12),
                  Obx(
                    () => LuxeSegmented(
                      items: const ['PKR', 'USD'],
                      index: controller.currencyPreference.value == 'USD' ? 1 : 0,
                      onChanged: (i) => controller.pickCurrencyPreference(i == 1 ? 'USD' : 'PKR'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Obx(
              () => LuxeButton(
                key: const Key('profileUpdate'),
                label: (controller.isUpdating.value ? 'Updating...' : 'Update Profile').tr,
                onPressed: controller.isUpdating.value ? null : controller.updateProfile,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
