import 'package:book_store_app/app/data/repositories/seller_product_repository.dart';
import 'package:book_store_app/app/modules/edit_seller_product/controllers/edit_seller_product_controller.dart';
import 'package:book_store_app/app/modules/seller/utils/product_limits.dart';
import 'package:book_store_app/app/modules/seller_products/controllers/seller_products_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

typedef _Full = ({Map<String, dynamic>? product, List<Map<String, dynamic>> variants});

class _Repo extends SellerProductRepository {
  _Repo(this.answers);
  final List<_Full> answers;
  int calls = 0;

  @override
  Future<_Full> getMyProduct(String productId) async => answers[calls < answers.length ? calls++ : answers.length - 1];
}

const _product = SellerProduct(id: 'p1', name: 'Tajweed Colour Cards', emoji: '', price: 650, type: 'Physical', status: ProductStatus.active, sold: 0);

void main() {
  tearDown(Get.reset);

  test('a failed variants request leaves no blank default variant and Save stays off', () async {
    final repo = _Repo([(product: null, variants: <Map<String, dynamic>>[])]);
    final c = EditSellerProductController(repository: repo, initialProduct: _product);
    Get.put(c); // onInit loads once
    await Future<void>.delayed(Duration.zero);
    expect(c.detailsLoadFailed.value, isTrue);
    expect(c.variants, isEmpty);
    expect(c.canSave, isFalse);
  });

  test('Retry loads the real variants after a failure', () async {
    final repo = _Repo([
      (product: null, variants: <Map<String, dynamic>>[]),
      (
        product: <String, dynamic>{'coverStyle': 'book'},
        variants: <Map<String, dynamic>>[
          {'price': 650, 'stock': 3, 'shippingWeight': '0.5 kg', 'isDefault': true},
        ],
      ),
    ]);
    final c = EditSellerProductController(repository: repo, initialProduct: _product);
    Get.put(c);
    await Future<void>.delayed(Duration.zero);
    expect(c.detailsLoadFailed.value, isTrue);
    expect(c.variants, isEmpty);
    await c.loadDetails();
    expect(c.detailsLoadFailed.value, isFalse);
    expect(c.variants, hasLength(1));
    expect(c.variants.first.priceCtrl.text, '650');
  });

  test('photo limit follows the API (20)', () => expect(kMaxProductImages, 20));
}
