import 'package:book_store_app/app/modules/seller_store_profile/controllers/seller_store_profile_controller.dart';
import 'package:book_store_app/app/modules/seller_store_profile/widgets/store_info_row.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StoreContactCard extends StatelessWidget {
  final SellerStoreProfileController c;
  const StoreContactCard({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    return LuxeSurface(
      child: Obx(() {
        final email = c.store.value?.sellerEmail ?? '';
        final phone = c.store.value?.sellerPhone ?? '';
        return Column(
          children: [
            StoreInfoRow(
              icon: Icons.mail_outline_rounded,
              label: 'Email',
              value: email.isEmpty ? '—' : email,
            ),
            Divider(
              height: 1,
              indent: 64,
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
            StoreInfoRow(
              icon: Icons.phone_outlined,
              label: 'Phone',
              value: phone.isEmpty ? '—' : phone,
            ),
          ],
        );
      }),
    );
  }
}
