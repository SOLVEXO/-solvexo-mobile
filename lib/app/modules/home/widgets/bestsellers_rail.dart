import 'package:book_store_app/app/data/repositories/product_repository.dart';
import 'package:book_store_app/app/modules/category/models/product_model.dart';
import 'package:book_store_app/app/modules/home/widgets/home_section_header.dart';
import 'package:book_store_app/app/modules/storefront/widgets/product_horizontal_section.dart';
import 'package:flutter/material.dart';

/// Home "Bestsellers" rail (GET /api/products/bestsellers). Hidden while
/// loading, on failure and when the server returns nothing.
class BestsellersRail extends StatefulWidget {
  const BestsellersRail({super.key, this.repository});
  final ProductRepository? repository;

  @override
  State<BestsellersRail> createState() => _BestsellersRailState();
}

class _BestsellersRailState extends State<BestsellersRail> {
  List<ProductModel> _products = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await (widget.repository ?? ProductRepository()).getBestsellers(limit: 10);
    if (mounted) setState(() => _products = list);
  }

  @override
  Widget build(BuildContext context) {
    if (_products.isEmpty) return const SizedBox.shrink();
    return Column(
      key: const Key('bestsellersRail'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HomeSectionHeader(title: 'Bestsellers'),
        ProductHorizontalSection(title: '', products: _products, showSold: true),
      ],
    );
  }
}
