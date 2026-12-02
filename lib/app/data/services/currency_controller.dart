import 'package:book_store_app/app/data/repositories/auth_repository.dart';
import 'package:book_store_app/app/data/repositories/exchange_rate_repository.dart';
import 'package:book_store_app/app/modules/profile/controllers/profile_controller.dart';
import 'package:book_store_app/shared_prefrences/app_prefrences.dart';
import 'package:book_store_app/utils/money.dart';
import 'package:get/get.dart';

/// App-wide buyer display currency — backs the currency dropdown next to the
/// Home notification icon and any product price shown across the app.
/// Mirrors the backend's `SUPPORTED_CURRENCIES` (`exchange-rate.schema.ts`)
/// and its USD-pivot conversion math (`ExchangeRateService.convert`).
///
/// Selection is cached locally so it survives restarts for guests too; for
/// logged-in buyers it is also saved server-side in the display-only
/// `displayCurrency` field (`PUT /api/users/profile`). It never touches the
/// charge currency (`currencyPreference`, the Edit Profile chips).
class CurrencyController extends GetxController {
  static const List<String> supportedCurrencies = ['PKR', 'USD'];
  static const String defaultCurrency = 'PKR';

  final ExchangeRateRepository _exchangeRateRepository =
      ExchangeRateRepository();
  CurrencyController({AuthRepository? authRepository}) : _authRepository = authRepository ?? AuthRepository();
  final AuthRepository _authRepository;

  /// The currency chosen on this device (null until the buyer picks one).
  String? _localChoice;

  final RxString selectedCurrency = defaultCurrency.obs;
  final RxMap<String, double> rates = <String, double>{}.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadInitialCurrency();
    _loadRates();
  }

  /// Which currency to SHOW: the account's saved display currency, else the
  /// choice made on this device, else the account's charge currency (a sensible
  /// default for a signed-in buyer), else [defaultCurrency]. Only supported
  /// codes count. Display only: this never decides what is charged.
  static String resolveDisplay({String? accountDisplay, String? local, String? accountCharge}) {
    for (final c in [accountDisplay, local, accountCharge]) {
      if (c != null && supportedCurrencies.contains(c)) return c;
    }
    return defaultCurrency;
  }

  Future<void> _loadInitialCurrency() async {
    final cached = await AppPreferences.getDisplayCurrency();
    if (cached != null && cached.isNotEmpty) {
      _localChoice = cached;
      selectedCurrency.value = cached;
    }
    if (await AppPreferences.isLoggedIn()) {
      final token = await AppPreferences.getAccessTokenAsync();
      final user = token == null ? null : await _authRepository.getUserProfile(token: token);
      adoptAccount(user?.displayCurrency, user?.currencyPreference);
    }
  }

  /// Shows the account's display currency (or, with none saved, this device's
  /// choice, or the charge currency as a default). Nothing is written to the
  /// server and the default is not stored as a choice.
  void adoptAccount(String? accountDisplay, String? accountCharge) {
    selectedCurrency.value = resolveDisplay(accountDisplay: accountDisplay, local: _localChoice, accountCharge: accountCharge);
  }

  Future<void> _loadRates() async {
    isLoading.value = true;
    final result = await _exchangeRateRepository.getCurrentRates();
    if (result != null) rates.assignAll(result);
    isLoading.value = false;
  }

  /// Switches the DISPLAY currency only. It is cached on the device and, for a
  /// signed-in buyer, saved in the account's `displayCurrency` field (the API's
  /// display-only field). The charge currency (`currencyPreference`, chosen on
  /// Edit Profile) is never written from here, so changing this menu cannot
  /// change what checkout charges.
  Future<void> setCurrency(String currency) async {
    if (currency == selectedCurrency.value) return;

    selectedCurrency.value = currency;
    _localChoice = currency;
    await AppPreferences.saveDisplayCurrency(currency);

    if (!await AppPreferences.isLoggedIn()) return;
    final token = await AppPreferences.getAccessTokenAsync();
    if (token == null) return;

    final updatedUser = await _authRepository.updateProfile(
      token: token,
      displayCurrency: currency,
    );
    if (updatedUser != null && Get.isRegistered<ProfileController>()) {
      Get.find<ProfileController>().user.value = updatedUser;
    }
  }

  /// Converts `amount` from `fromCurrency` (the product/order's own
  /// currency) into [selectedCurrency]. Falls back to the raw amount when a
  /// rate isn't available yet rather than showing nothing.
  double convert(double amount, String? fromCurrency) {
    final from = (fromCurrency == null || fromCurrency.isEmpty)
        ? defaultCurrency
        : fromCurrency;
    final to = selectedCurrency.value;
    if (from == to) return amount;

    final fromRate = rates[from];
    final toRate = rates[to];
    if (fromRate == null || toRate == null || fromRate == 0) return amount;

    final amountInUsd = amount / fromRate;
    final converted = amountInUsd * toRate;
    return to == 'PKR'
        ? converted.roundToDouble()
        : (converted * 100).round() / 100;
  }

  /// [convert] + the one money formatter (docs Part B 2.2: PKR `Rs 1,440`,
  /// USD `$12.50`). Display only. [decimals] is kept for old callers.
  String format(double amount, String? fromCurrency, {int decimals = 2}) {
    return Money.format(convert(amount, fromCurrency), selectedCurrency.value);
  }
}
