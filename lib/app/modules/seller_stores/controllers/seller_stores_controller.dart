import 'package:book_store_app/app/data/models/common_models/store_model.dart';
import 'package:book_store_app/app/data/repositories/seller_repository.dart';
import 'package:book_store_app/app/modules/profile/controllers/profile_controller.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/shared_prefrences/app_prefrences.dart';
import 'package:book_store_app/app/modules/seller/utils/store_currency.dart';
import 'package:get/get.dart';

// ── Display model (consumed by StoreCard widget) ───────────────────────────────

class SellerStore {
  final String id;
  final String name;
  final String category;
  final String initials;
  final String logo;
  final String plan;
  final String sellerType;
  final bool isActive;
  final String status;
  final int productCount;
  final double totalSales;

  const SellerStore({
    required this.id,
    required this.name,
    required this.category,
    required this.initials,
    this.logo = '',
    this.plan = '',
    this.sellerType = '',
    this.isActive = true,
    this.status = '',
    this.productCount = 0,
    this.totalSales = 0,
  });

  factory SellerStore.fromModel(StoreModel m) => SellerStore(
    id: m.id,
    name: m.name,
    // Use sellerTypeLabel as subtitle until a category-name lookup is available
    category: m.sellerTypeLabel,
    initials: m.initials,
    logo: m.logo,
    plan: m.plan,
    sellerType: m.sellerType,
    isActive: m.isActive,
    status: m.status,
    productCount: m.productCount,
    totalSales: m.totalSalesUSD,
  );
}

// ── Controller ─────────────────────────────────────────────────────────────────

class SellerStoresController extends GetxController {
  final _repo = SellerRepository();

  final RxBool isLoading = true.obs;

  /// The stores request failed (not "no stores"): show an error + Retry and
  /// never send the seller to onboarding.
  final RxBool loadFailed = false.obs;
  final RxList<SellerStore> stores = <SellerStore>[].obs;

  // Profile — populated from preferences first, enriched from API response
  final RxString userName = ''.obs;
  final RxString userEmail = ''.obs;
  final RxString userInitials = 'S'.obs;
  final RxString userProfileImage = ''.obs;

  int get storeCount => stores.length;
  int get totalProducts => stores.fold(0, (sum, s) => sum + s.productCount);

  @override
  void onInit() {
    super.onInit();
    _loadProfileFromPrefs();
    _syncProfileImage();
    _loadStores();
  }

  // ── Profile ───────────────────────────────────────────────────────────────

  Future<void> _loadProfileFromPrefs() async {
    final name = await AppPreferences.getUserName();
    final email = await AppPreferences.getUserEmail();
    if (name != null && name.trim().isNotEmpty) {
      userName.value = name.trim();
      _updateInitials(name.trim());
    }
    if (email != null) userEmail.value = email;
  }

  void _syncProfileImage() {
    try {
      final profileCtrl = Get.find<ProfileController>();
      final img = profileCtrl.user.value?.profileImage ?? '';
      if (img.isNotEmpty) userProfileImage.value = img;
      ever(profileCtrl.user, (user) {
        final url = user?.profileImage ?? '';
        if (url.isNotEmpty) userProfileImage.value = url;
      });
    } catch (_) {}
  }

  void _updateInitials(String name) {
    final parts = name.trim().split(' ');
    userInitials.value = (parts.length >= 2)
        ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
        : parts[0].isNotEmpty
        ? parts[0][0].toUpperCase()
        : 'S';
  }

  // ── API ───────────────────────────────────────────────────────────────────

  Future<void> _loadStores() async {
    isLoading.value = true;
    loadFailed.value = false;

    final models = await _repo.getMyStores();

    if (models == null) {
      loadFailed.value = true;
      isLoading.value = false;
      return;
    }

    // Onboarding only when the API succeeded and returned 0 stores.
    if (models.isEmpty) {
      isLoading.value = false;
      Get.offAllNamed(Routes.sellerOnboarding);
      return;
    }

    // One store per seller (docs Part B 1): open its Dashboard directly.
    // The picker stays only for legacy sellers with more than one store.
    if (models.length == 1) {
      final only = models.first;
      await AppPreferences.saveStoreId(only.id);
      await AppPreferences.saveStoreName(only.name);
      await StoreCurrency.set(only.baseCurrency);
      isLoading.value = false;
      Get.offAllNamed(Routes.sellerHome);
      return;
    }

    stores.assignAll(models.map(SellerStore.fromModel));

    // Enrich profile display from API if prefs were empty
    final first = models.first;
    if (userName.value.isEmpty && first.sellerName.isNotEmpty) {
      userName.value = first.sellerName;
      _updateInitials(first.sellerName);
    }
    if (userEmail.value.isEmpty && first.sellerEmail.isNotEmpty) {
      userEmail.value = first.sellerEmail;
    }

    // On first launch, default the active store to the first one returned
    final savedId = await AppPreferences.getStoreId();
    if (savedId == null || savedId.isEmpty) {
      await AppPreferences.saveStoreId(first.id);
      await AppPreferences.saveStoreName(first.name);
    }

    isLoading.value = false;
  }

  // ── Actions ───────────────────────────────────────────────────────────────

  Future<void> refreshStores() => _loadStores();

  /// Saves the selected store ID so the rest of the seller app can use it,
  /// then navigates to the seller home (dashboard).
  Future<void> openStore(SellerStore store) async {
    await AppPreferences.saveStoreId(store.id);
    await AppPreferences.saveStoreName(store.name);
    await StoreCurrency.load();
    Get.offAllNamed(Routes.sellerHome);
  }
}
