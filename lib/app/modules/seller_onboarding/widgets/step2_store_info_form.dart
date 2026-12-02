import 'package:book_store_app/app/modules/seller_onboarding/controllers/seller_onboarding_controller.dart';
import 'package:book_store_app/app/modules/seller_onboarding/widgets/onboarding_option_card.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Step2StoreInfoForm extends StatelessWidget {
  final SellerOnboardingController controller;

  const Step2StoreInfoForm({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const OnboardingStepHeader(
          title: 'Tell us about your store',
          hint: 'You can always update these details later from Settings.',
        ),
        _LogoUpload(controller: controller),
        const SizedBox(height: 18),
        LuxeField(
          key: const Key('store_name'),
          label: 'Store name *',
          controller: controller.storeNameCtrl,
          onChanged: (v) => controller.storeName.value = v,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),
        SellerFormSection(
          title: 'Store category',
          child: Obx(() => SellerPickerField(
                text: controller.storeCategory.value,
                placeholder: 'Select your main category',
                loading: controller.isLoadingCategories.value,
                onTap: controller.pickCategory,
              )),
        ),
        const SizedBox(height: 16),
        SellerFormSection(
          title: 'Store currency *',
          hint: "This is the currency for your prices and payouts. It can't be changed after your store is created.",
          child: Obx(() => SellerPickerField(
                text: controller.storeCurrency.value,
                placeholder: 'Select the currency for your prices',
                onTap: controller.pickCurrency,
              )),
        ),
        const SizedBox(height: 16),
        LuxeField(
          key: const Key('store_desc'),
          label: 'Store description (optional)',
          controller: controller.storeDescCtrl,
          onChanged: (v) => controller.storeDescription.value = v,
          maxLines: 4,
        ),
        Obx(() {
          if (controller.canProceed) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text('Store name and currency are required to continue.',
                style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant)),
          );
        }),
      ]),
    );
  }
}

class _LogoUpload extends StatelessWidget {
  final SellerOnboardingController controller;
  const _LogoUpload({required this.controller});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return LuxeSurface(
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        Obx(() {
          final file = controller.logoFile.value;
          return GestureDetector(
            onTap: controller.pickLogo,
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: cs.surfaceContainerHighest,
                border: Border.all(color: cs.outlineVariant),
                image: file != null ? DecorationImage(image: FileImage(file), fit: BoxFit.cover) : null,
              ),
              child: file == null ? Icon(Icons.add_a_photo_outlined, color: cs.primary) : null,
            ),
          );
        }),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Store logo', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: cs.onSurface)),
            const SizedBox(height: 2),
            Text('PNG or JPG, at least 200×200 px.', style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant)),
            const SizedBox(height: 6),
            Obx(() => TextButton(
                  key: const Key('pick_logo'),
                  style: TextButton.styleFrom(minimumSize: const Size(64, 44), padding: EdgeInsets.zero, alignment: Alignment.centerLeft),
                  onPressed: controller.pickLogo,
                  child: Text(controller.logoFile.value != null ? 'Change photo' : 'Choose file',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                )),
          ]),
        ),
      ]),
    );
  }
}
