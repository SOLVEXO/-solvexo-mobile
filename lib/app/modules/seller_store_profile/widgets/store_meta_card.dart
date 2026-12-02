import 'package:book_store_app/app/data/models/common_models/store_status_style.dart';
import 'package:book_store_app/app/modules/seller_store_profile/controllers/seller_store_profile_controller.dart';
import 'package:book_store_app/app/modules/seller_store_profile/widgets/store_info_row.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StoreMetaCard extends StatelessWidget {
  final SellerStoreProfileController c;
  const StoreMetaCard({super.key, required this.c});

  static const _months = [
    '',
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    final line = Divider(
      height: 1,
      indent: 64,
      color: Theme.of(context).colorScheme.outlineVariant,
    );
    return LuxeSurface(
      child: Obx(() {
        final s = c.store.value;
        final status = storeStatusStyle(s?.status ?? '');
        return Column(
          children: [
            StoreInfoRow(
              icon: Icons.category_outlined,
              label: 'Category',
              value: c.categoryName,
            ),
            line,
            StoreInfoRow(
              icon: Icons.calendar_today_outlined,
              label: 'Member since',
              value: s != null
                  ? '${_months[s.createdAt.month]} ${s.createdAt.year}'
                  : '—',
            ),
            line,
            StoreInfoRow(
              icon: Icons.storefront_outlined,
              label: 'Store status',
              value: status.label,
              valueColor: status.color,
            ),
            line,
            // Read-only: only an admin can switch a store to Edudeen fulfilment.
            StoreInfoRow(
              icon: Icons.local_shipping_outlined,
              label: 'Order fulfilment',
              value: s?.fulfillmentMode == 'platform'
                  ? 'Fulfilled by Edudeen'
                  : 'Shipped by you',
            ),
          ],
        );
      }),
    );
  }
}
