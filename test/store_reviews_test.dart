import 'dart:convert';
import 'dart:io';

import 'package:book_store_app/app/data/models/storefront/store_review_model.dart';
import 'package:book_store_app/app/data/repositories/storefront_repository.dart';
import 'package:book_store_app/app/modules/storefront/widgets/store_reviews_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

/// Real GET /api/rating/store/:id/reviews response (public; name redacted).
Map<String, dynamic> _fixtureData() => (jsonDecode(File('test/fixtures/store_reviews_response.json').readAsStringSync()) as Map)['data'] as Map<String, dynamic>;

class _Repo extends StorefrontRepository {
  _Repo(this.pages);
  final List<Object> pages; // StoreReviewsPage or an Exception, consumed in order
  int calls = 0;

  @override
  Future<StoreReviewsPage> getStoreReviews(String storeId, {int page = 1, int limit = 10}) async {
    final next = pages[calls < pages.length ? calls : pages.length - 1];
    calls++;
    if (next is Exception) throw next;
    return next as StoreReviewsPage;
  }
}

Future<void> _pump(WidgetTester tester, _Repo repo) async {
  await tester.pumpWidget(GetMaterialApp(home: Scaffold(body: SingleChildScrollView(child: StoreReviewsList(storeId: 's1', repository: repo)))));
  await tester.pump();
  await tester.pump();
}

void main() {
  test('parses the real response (fixture)', () {
    final page = StoreReviewsPage.fromJson(_fixtureData());
    expect(page.totalReviews, 1);
    expect(page.averageRating, 5);
    expect(page.reviews.single.rating, 5);
    expect(page.reviews.single.comment, 'good good good');
    expect(page.reviews.single.verified, isTrue);
    expect(page.reviews.single.productTitle, isNull); // the API sends the slug only
    expect(page.hasMore, isFalse);
  });

  testWidgets('shows the review and the rating summary', (tester) async {
    await _pump(tester, _Repo([StoreReviewsPage.fromJson(_fixtureData())]));
    expect(find.text('good good good'), findsOneWidget);
    expect(find.text('5.0'), findsOneWidget);
    expect(find.byKey(const Key('storeReviewsMore')), findsNothing);
  });

  testWidgets('error shows Retry, and Retry loads again', (tester) async {
    final repo = _Repo([Exception('boom'), StoreReviewsPage.fromJson(_fixtureData())]);
    await _pump(tester, repo);
    expect(find.byKey(const Key('storeReviewsRetry')), findsOneWidget);
    await tester.tap(find.byKey(const Key('storeReviewsRetry')));
    await tester.pump();
    await tester.pump();
    expect(find.text('good good good'), findsOneWidget);
    expect(repo.calls, 2);
  });

  testWidgets('empty state', (tester) async {
    await _pump(tester, _Repo([const StoreReviewsPage(reviews: [], averageRating: 0, totalReviews: 0, page: 1, totalPages: 0)]));
    expect(find.byKey(const Key('storeReviewsEmpty')), findsOneWidget);
  });

  testWidgets('Load more appends the next page', (tester) async {
    final first = StoreReviewsPage.fromJson({
      ..._fixtureData(),
      'pagination': {'page': 1, 'limit': 1, 'total': 2, 'totalPages': 2},
    });
    final second = StoreReviewsPage(reviews: const [StoreReview(rating: 4, customerName: 'Customer', comment: 'second page')], averageRating: 5, totalReviews: 2, page: 2, totalPages: 2);
    await _pump(tester, _Repo([first, second]));
    expect(find.byKey(const Key('storeReviewsMore')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('storeReviewsMore')));
    await tester.tap(find.byKey(const Key('storeReviewsMore')));
    await tester.pump();
    await tester.pump();
    expect(find.text('second page'), findsOneWidget);
    expect(find.byKey(const Key('storeReviewsMore')), findsNothing);
  });
}
