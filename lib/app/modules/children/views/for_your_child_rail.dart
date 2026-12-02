import 'package:book_store_app/app/data/repositories/children_repository.dart';
import 'package:book_store_app/app/data/repositories/product_repository.dart';
import 'package:book_store_app/app/modules/category/models/product_model.dart';
import 'package:book_store_app/app/modules/profile/controllers/profile_controller.dart';
import 'package:book_store_app/app/modules/storefront/widgets/product_horizontal_section.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/shared_prefrences/app_prefrences.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// "For your child" on Home (B4): one chip per saved child that has a class,
/// and the products covering the selected child's class (GET
/// products-by-category, `class` = slug). The first child is selected by
/// default. Hidden for guests, without children, or when nothing matches.
class ForYourChildRail extends StatefulWidget {
  const ForYourChildRail({super.key});

  @override
  State<ForYourChildRail> createState() => _ForYourChildRailState();
}

class _ForYourChildRailState extends State<ForYourChildRail> {
  List<Child> _kids = const [];
  int _selected = 0;
  List<ProductModel> _products = const [];
  Worker? _userWorker;

  Child? get _child => _kids.isEmpty ? null : _kids[_selected.clamp(0, _kids.length - 1)];

  @override
  void initState() {
    super.initState();
    _load();
    // Reload when the account changes (login, logout, buyer <-> seller):
    // the rail is personal and must never show the previous user's child.
    if (Get.isRegistered<ProfileController>()) {
      _userWorker = ever(Get.find<ProfileController>().user, (_) => _load());
    }
  }

  @override
  void dispose() {
    _userWorker?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      if (!await AppPreferences.isBuyerSession()) {
        if (mounted && _kids.isNotEmpty) setState(() => _kids = const []);
        return;
      }
      final kids = (await ChildrenRepository().list()).where((c) => c.gradeLabel != null).toList();
      if (!mounted) return;
      setState(() {
        _kids = kids;
        _selected = 0;
      });
      await _loadProducts();
    } catch (_) {
      // A personal rail never blocks Home.
    }
  }

  Future<void> _loadProducts() async {
    final child = _child;
    if (child == null) return;
    try {
      final r = await ProductRepository().getProductsByCategory(classLevel: child.gradeLabel, limit: 10);
      if (!mounted || _child?.id != child.id) return;
      setState(() => _products = r?.products ?? const []);
    } catch (_) {
      if (mounted) setState(() => _products = const []);
    }
  }

  @override
  Widget build(BuildContext context) {
    final child = _child;
    if (child == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 20, 8),
          child: Text('FOR YOUR CHILD'.tr, style: const TextStyle(fontSize: 12, letterSpacing: 1.6, fontWeight: FontWeight.w600, color: Luxe.goldDeep)),
        ),
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
            itemCount: _kids.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) => LuxeChip(
              key: Key('childChip$i'),
              label: '${_kids[i].name} · ${_kids[i].gradeLabel}',
              selected: i == _selected,
              onTap: () {
                if (i == _selected) return;
                setState(() {
                  _selected = i;
                  _products = const [];
                });
                _loadProducts();
              },
            ),
          ),
        ),
        const SizedBox(height: 10),
        if (_products.isNotEmpty)
          ProductHorizontalSection(key: const Key('forYourChild'), title: '${'For'.tr} ${child.name}', products: _products),
      ],
    );
  }
}
