import 'dart:convert';
import 'dart:io';

import 'package:book_store_app/app/data/repositories/product_repository.dart';
import 'package:book_store_app/app/data/services/currency_controller.dart';
import 'package:book_store_app/app/modules/category/models/product_model.dart';
import 'package:book_store_app/app/modules/campaign_products/views/campaign_products_view.dart';
import 'package:book_store_app/app/modules/home/widgets/bestsellers_rail.dart';
import 'package:book_store_app/app/network/api_constaints.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

/// CurrencyController without its network calls (rates / profile).
class _NoNetCurrency extends CurrencyController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

class _FakeRepo extends ProductRepository {
  _FakeRepo({this.best = const [], this.campaign});
  final List<ProductModel> best;
  final ProductListResponse? campaign;
  int campaignCalls = 0;
  String? lastCampaignId;

  @override
  Future<List<ProductModel>> getBestsellers({int limit = 10}) async => best;

  @override
  Future<ProductListResponse?> getProductsByCategory({
    String? categoryId, int page = 1, int limit = 10, String? productType, double? minPrice, double? maxPrice,
    double? minRating, String? sortBy, String? classLevel, String? campaignId,
  }) async {
    campaignCalls++;
    lastCampaignId = campaignId;
    return campaign;
  }
}

/// Real GET /api/products/bestsellers response (public data), 1 product.
ProductModel _fixtureProduct({int? purchaseCount}) {
  final d = jsonDecode(File('test/fixtures/bestsellers_response.json').readAsStringSync()) as Map<String, dynamic>;
  final json = Map<String, dynamic>.from((d['data']['products'] as List).first as Map);
  if (purchaseCount != null) json['purchaseCount'] = purchaseCount;
  json['images'] = <String>[]; // no network image loading in tests (cover paints the title)
  return ProductModel.fromJson(json);
}

void main() {
  setUp(() => Get.put<CurrencyController>(_NoNetCurrency(), permanent: true));
  tearDown(Get.reset);

  test('the bestsellers URL and the campaignId filter', () {
    expect(ApiConstants.bestsellers(limit: 5), endsWith('/products/bestsellers?limit=5'));
    expect(ApiConstants.getProductsByCategory(campaignId: 'c1'), contains('campaignId=c1'));
    expect(ApiConstants.getProductsByCategory(), isNot(contains('campaignId')));
  });

  testWidgets('rail hides when the server returns nothing', (tester) async {
    await tester.pumpWidget(GetMaterialApp(home: Scaffold(body: BestsellersRail(repository: _FakeRepo()))));
    await tester.pump();
    expect(find.byKey(const Key('bestsellersRail')), findsNothing);
  });

  testWidgets('"N sold" only from 10 units', (tester) async {
    final many = _fixtureProduct(purchaseCount: 25);
    await tester.pumpWidget(GetMaterialApp(home: Scaffold(body: SingleChildScrollView(child: BestsellersRail(repository: _FakeRepo(best: [many]))))));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('bestsellersRail')), findsOneWidget);
    expect(find.textContaining('25'), findsOneWidget);
    expect(find.text('Free'), findsOneWidget); // the fixture course costs 0
    Get.reset();
    Get.put<CurrencyController>(_NoNetCurrency(), permanent: true);

    final few = _fixtureProduct(purchaseCount: 6);
    await tester.pumpWidget(GetMaterialApp(home: Scaffold(body: SingleChildScrollView(child: BestsellersRail(repository: _FakeRepo(best: [few]))))));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('bestsellersRail')), findsOneWidget);
    expect(find.textContaining('6 '), findsNothing);
  });

  testWidgets('campaign screen: error shows Retry, retry asks again with the id', (tester) async {
    final repo = _FakeRepo(); // campaign null = failure
    await tester.pumpWidget(GetMaterialApp(home: CampaignProductsView(campaignId: 'c9', title: 'Sale', repository: repo)));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('campaignRetry')), findsOneWidget);
    expect(repo.lastCampaignId, 'c9');
    await tester.tap(find.byKey(const Key('campaignRetry')));
    await tester.pump();
    await tester.pump();
    expect(repo.campaignCalls, 2);
  });

  testWidgets('campaign screen: empty state', (tester) async {
    final repo = _FakeRepo(campaign: ProductListResponse(total: 0, page: 1, pages: 1, products: const []));
    await tester.pumpWidget(GetMaterialApp(home: CampaignProductsView(campaignId: 'c9', repository: repo)));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('campaignEmpty')), findsOneWidget);
  });
}
