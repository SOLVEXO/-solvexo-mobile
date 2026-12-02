import 'package:book_store_app/app/modules/seller_store_profile/controllers/seller_store_profile_controller.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StoreEditSaveBar extends StatelessWidget {
  final SellerStoreProfileController c;
  final double bottomInset;

  const StoreEditSaveBar({
    super.key,
    required this.c,
    required this.bottomInset,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => SellerSaveBar(
        label: 'Save changes',
        busy: c.isSaving.value,
        onPressed: c.canSave && !c.isSaving.value ? c.save : null,
        secondaryLabel: 'Discard',
        onSecondary: c.isSaving.value ? null : c.cancelEditing,
        hint: c.canSave ? null : 'Add a store name and pick what you sell.',
      ),
    );
  }
}
