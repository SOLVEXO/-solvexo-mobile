import 'package:book_store_app/app/components/common_image_view.dart';
import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/modules/seller/widgets/screen_states.dart';
import 'package:book_store_app/app/modules/seller_edit_profile/controllers/seller_edit_profile_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Seller profile: photo, name, phone. The email is read-only (the API never
/// changes the login email from here).
class SellerEditProfileView extends StatelessWidget {
  SellerEditProfileView({super.key});

  final SellerEditProfileController controller = Get.put(SellerEditProfileController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          CustomAppBarTwo(title: 'Edit profile'),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) return const ListSkeleton(rows: 3, rowHeight: 110);
              return GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    _AvatarCard(controller: controller),
                    const SizedBox(height: 16),
                    _FormCard(controller: controller),
                    const SizedBox(height: 20),
                    Obx(() => LuxeButton(
                          key: const Key('save_profile'),
                          label: controller.isUpdating.value ? 'Saving…' : 'Save changes',
                          height: 52,
                          loading: controller.isUpdating.value,
                          onPressed: controller.isUpdating.value ? null : controller.saveProfile,
                        )),
                  ]),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _AvatarCard extends StatelessWidget {
  final SellerEditProfileController controller;
  const _AvatarCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return LuxeSurface(
      padding: const EdgeInsets.all(20),
      child: Obx(() {
        final imageFile = controller.selectedImage.value;
        final profileUrl = controller.user.value?.profileImage;
        final name = controller.user.value?.name ?? '';
        final email = controller.user.value?.email ?? '';
        return Row(children: [
          Stack(children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: cs.outlineVariant, width: 2)),
              child: ClipOval(
                child: imageFile != null
                    ? Image.file(imageFile, fit: BoxFit.cover)
                    : (profileUrl != null && profileUrl.isNotEmpty)
                        ? CommonImageView(url: profileUrl, fit: BoxFit.cover, width: 84, height: 84)
                        : ColoredBox(
                            color: cs.primaryContainer,
                            child: Center(
                              child: Text(controller.initials,
                                  style: TextStyle(fontFamily: Luxe.serif, fontSize: 28, fontWeight: FontWeight.w600, color: cs.onPrimaryContainer)),
                            ),
                          ),
              ),
            ),
            if (controller.isUploadingImage.value)
              Positioned.fill(
                child: ClipOval(
                  child: ColoredBox(
                    color: Colors.black38,
                    child: const Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))),
                  ),
                ),
              ),
          ]),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (name.isNotEmpty) Text(name, style: TextStyle(fontFamily: Luxe.serif, fontSize: 19, fontWeight: FontWeight.w600, color: cs.onSurface)),
              if (email.isNotEmpty) Text(email, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
              const SizedBox(height: 6),
              TextButton.icon(
                key: const Key('change_photo'),
                style: TextButton.styleFrom(minimumSize: const Size(64, 44), padding: EdgeInsets.zero, alignment: Alignment.centerLeft),
                onPressed: controller.showImagePickerSheet,
                icon: const Icon(Icons.photo_camera_outlined, size: 18),
                label: const Text('Change photo', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ]),
          ),
        ]);
      }),
    );
  }
}

class _FormCard extends StatelessWidget {
  final SellerEditProfileController controller;
  const _FormCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return LuxeSurface(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: controller.formKey,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          LuxeField(
            key: const Key('profile_name'),
            label: 'Full name',
            controller: controller.nameController,
            validator: controller.validateName,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 14),
          // Read-only: the API never changes the login email here.
          LuxeField(
            key: const Key('profile_email'),
            label: 'Email address',
            controller: controller.emailController,
            enabled: false,
            keyboardType: TextInputType.emailAddress,
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text("Your login email can't be changed here.",
                style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ),
          const SizedBox(height: 14),
          LuxeField(
            key: const Key('profile_phone'),
            label: 'Phone number (optional)',
            controller: controller.phoneController,
            validator: controller.validatePhone,
            keyboardType: TextInputType.phone,
          ),
        ]),
      ),
    );
  }
}
