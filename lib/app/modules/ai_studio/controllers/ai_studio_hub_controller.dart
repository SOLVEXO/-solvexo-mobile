import 'package:book_store_app/config/app_config.dart';
import 'package:book_store_app/app/data/models/ai_studio/ai_credits_overview_model.dart';
import 'package:book_store_app/app/data/repositories/ai_studio_repository.dart';
import 'package:book_store_app/app/data/repositories/platform_plans_repository.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/shared_prefrences/app_prefrences.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class AiStudioHubController extends GetxController {
  AiStudioHubController({AiStudioRepository? repo}) : _repo = repo ?? AiStudioRepository();

  final AiStudioRepository _repo;
  final PlatformPlansRepository _platformRepo = PlatformPlansRepository();

  String storeId = '';
  final RxBool isLoading = true.obs;
  final RxBool isBuyingCredits = false.obs;
  final Rx<AiCreditsOverviewModel?> credits = Rx<AiCreditsOverviewModel?>(null);

  /// True when the credits call failed (the hub shows an error card + Retry).
  final RxBool loadFailed = false.obs;

  @override
  void onInit() {
    super.onInit();
    _init();
  }

  Future<void> _init() async {
    storeId = await AppPreferences.getStoreId() ?? '';
    if (storeId.isEmpty) {
      debugPrint('⚠️ AiStudioHubController: no storeId in prefs');
      loadFailed.value = true;
      isLoading.value = false;
      return;
    }
    await refresh();
  }

  @override
  Future<void> refresh() async {
    isLoading.value = true;
    credits.value = await _repo.getCredits(storeId);
    loadFailed.value = credits.value == null;
    isLoading.value = false;
  }

  Future<void> buyCredits() async {
    if (!AppFeatures.digitalPurchases || isBuyingCredits.value) return;
    isBuyingCredits.value = true;
    final ok = await _platformRepo.purchaseAddon(storeId, addonType: 'extra_ai_credits');
    isBuyingCredits.value = false;
    if (ok) await refresh();
  }

  /// Opens a tool and, when the seller comes back, reads the credits again
  /// from the same endpoint so the balance and meter are not stale. The
  /// generate answer carries no remaining balance, only `creditsCharged`.
  Future<void> openTool(String route) async {
    await Get.toNamed(route);
    await reloadCredits();
  }

  /// Re-reads the credits without the loading skeleton. A failed re-read
  /// keeps what is on screen.
  Future<void> reloadCredits() async {
    if (storeId.isEmpty) return;
    final fresh = await _repo.getCredits(storeId);
    if (fresh == null) return;
    credits.value = fresh;
    loadFailed.value = false;
  }

  void openHistory() => Get.toNamed(Routes.aiStudioHistory);
}
