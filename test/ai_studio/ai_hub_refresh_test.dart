import 'package:book_store_app/app/data/models/ai_studio/ai_credits_overview_model.dart';
import 'package:book_store_app/app/data/repositories/ai_studio_repository.dart';
import 'package:book_store_app/app/modules/ai_studio/controllers/ai_studio_hub_controller.dart';
import 'package:book_store_app/app/modules/ai_studio/views/ai_studio_hub_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

AiCreditsOverviewModel _credits(int balance, int used) => AiCreditsOverviewModel(
      balance: balance,
      monthlyAllowance: 200,
      toolCosts: const {'listing_writer': 5},
      usedThisMonth: used,
      usageByTool: const [],
      transactions: const [],
    );

/// Answers like the credits endpoint, one answer per call.
class _FakeRepo extends AiStudioRepository {
  final List<AiCreditsOverviewModel?> answers;
  int calls = 0;
  _FakeRepo(this.answers);

  @override
  Future<AiCreditsOverviewModel?> getCredits(String storeId) async => answers[calls++ < answers.length ? calls - 1 : answers.length - 1];
}

void main() {
  setUp(() {
    Get.reset();
    SharedPreferences.setMockInitialValues({});
  });

  test('reloadCredits reads the same endpoint again without the loading skeleton', () async {
    final repo = _FakeRepo([_credits(25, 160), _credits(20, 165)]);
    final c = AiStudioHubController(repo: repo)..storeId = 's1';
    await c.reloadCredits();
    expect(c.credits.value!.balance, 25);
    c.isLoading.value = false;
    await c.reloadCredits();
    expect(repo.calls, 2);
    expect(c.credits.value!.balance, 20);
    expect(c.isLoading.value, isFalse);
  });

  test('a failed re-read keeps the credits on screen', () async {
    final repo = _FakeRepo([_credits(25, 160), null]);
    final c = AiStudioHubController(repo: repo)..storeId = 's1';
    await c.reloadCredits();
    await c.reloadCredits();
    expect(c.credits.value!.balance, 25);
    expect(c.loadFailed.value, isFalse);
  });

  testWidgets('coming back from a tool refreshes the balance shown on the hub', (t) async {
    SharedPreferences.setMockInitialValues({'store_id': 's1'});
    final repo = _FakeRepo([_credits(25, 160), _credits(20, 165)]);
    Get.put(AiStudioHubController(repo: repo));
    await t.pumpWidget(GetMaterialApp(
      initialRoute: '/hub',
      getPages: [
        GetPage(name: '/hub', page: () => const AiStudioHubView()),
        GetPage(name: '/seller/ai-studio/listing-writer', page: () => Scaffold(body: Center(child: TextButton(onPressed: Get.back, child: const Text('BACK'))))),
      ],
    ));
    await t.pump(const Duration(milliseconds: 800));
    expect(find.text('25'), findsOneWidget);

    await t.tap(find.byKey(const Key('tool_listing_writer')));
    await t.pumpAndSettle();
    await t.tap(find.text('BACK'));
    await t.pumpAndSettle();
    await t.pump(const Duration(milliseconds: 800));

    expect(repo.calls, 2);
    expect(find.text('20'), findsOneWidget);
    expect(find.text('165 of 200 used this month'), findsOneWidget);
  });
}
