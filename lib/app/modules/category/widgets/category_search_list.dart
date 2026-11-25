import 'package:book_store_app/app/components/buyer_states.dart';
import 'package:book_store_app/app/modules/category/controllers/category_controller.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CategorySearchList extends StatelessWidget {
  final CategoryController controller;

  const CategorySearchList({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.searchResults.isEmpty) {
        return CategoryEmptyView(text: 'No categories found'.tr);
      }
      return ListView.separated(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 28),
        itemCount: controller.searchResults.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, index) {
          final category = controller.searchResults[index];
          return LuxeSurface(
            child: LuxeListItem(
              title: category.name,
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: Luxe.gold.withValues(alpha: .16), borderRadius: BorderRadius.circular(13)),
                child: const Icon(Icons.category_outlined, size: 20, color: Luxe.goldDeep),
              ),
              onTap: () => Get.toNamed(Routes.subCategoryView, arguments: {'categoryId': category.id, 'categoryName': category.name}),
            ),
          );
        },
      );
    });
  }
}

class CategoryEmptyView extends StatelessWidget {
  final String text;

  const CategoryEmptyView({super.key, this.text = 'No categories available'});

  @override
  Widget build(BuildContext context) => BuyerEmpty(icon: Icons.search_off_rounded, title: text);
}
