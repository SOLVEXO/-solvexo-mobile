import 'package:book_store_app/app/modules/seller_store_profile/controllers/seller_store_profile_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StoreAboutCard extends StatelessWidget {
  final SellerStoreProfileController c;
  const StoreAboutCard({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Obx(() {
      final desc = c.store.value?.description ?? '';
      return LuxeSurface(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'About the store',
              style: TextStyle(
                fontFamily: Luxe.serif,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              desc.isEmpty ? 'No description added yet.' : desc,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: desc.isEmpty ? cs.onSurfaceVariant : cs.onSurface,
              ),
            ),
          ],
        ),
      );
    });
  }
}
