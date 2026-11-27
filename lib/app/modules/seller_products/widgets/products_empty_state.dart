import 'package:book_store_app/app/modules/seller/widgets/screen_states.dart';
import 'package:flutter/material.dart';

class ProductsEmptyState extends StatelessWidget {
  final bool isSearch;

  const ProductsEmptyState({super.key, this.isSearch = false});

  @override
  Widget build(BuildContext context) => EmptyMessage(
        icon: isSearch ? Icons.search_off_rounded : Icons.inventory_2_outlined,
        title: isSearch ? 'No products match your search' : 'No products found',
        body: isSearch ? 'Try a different keyword' : 'Add your first product to get started',
      );
}
