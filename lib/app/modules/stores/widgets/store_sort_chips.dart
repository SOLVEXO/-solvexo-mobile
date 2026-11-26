import 'package:book_store_app/app/modules/stores/controllers/stores_controller.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Sort chips for the Stores browse screen (Luxe).
class StoreSortChips extends StatelessWidget {
  StoreSortChips({super.key});

  final StoresController controller = Get.find();

  static const _options = [
    ('followers', 'Followers'),
    ('rating', 'Top Rated'),
    ('newest', 'Newest'),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: LuxeEdgeFade(child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.only(start: 20, end: 40),
        itemCount: _options.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final (value, label) = _options[i];
          return Obx(() => LuxeChip(label: label.tr, selected: controller.sort.value == value, onTap: () => controller.changeSort(value)));
        },
      )),
    );
  }
}
