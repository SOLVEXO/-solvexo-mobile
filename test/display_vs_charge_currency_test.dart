import 'package:book_store_app/app/data/models/common_models/user_model.dart';
import 'package:book_store_app/app/data/repositories/auth_repository.dart';
import 'package:book_store_app/app/data/services/currency_controller.dart';
import 'package:book_store_app/shared_prefrences/app_prefrences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Records what the app writes to PUT /api/users/profile.
class _RecordingAuth extends AuthRepository {
  final writes = <Map<String, String?>>[];

  @override
  Future<UserModel?> updateProfile({
    required String token,
    String? name,
    String? email,
    String? phone,
    String? profileImage,
    String? address,
    String? currencyPreference,
    String? displayCurrency,
  }) async {
    writes.add({'currencyPreference': currencyPreference, 'displayCurrency': displayCurrency});
    return null;
  }
}

class _Currency extends CurrencyController {
  _Currency(AuthRepository a) : super(authRepository: a);
  @override
  // ignore: must_call_super
  void onInit() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.initSecureStorage();
    await AppPreferences.clearAccessToken();
  });

  Future<void> signIn() async {
    await AppPreferences.initSecureStorage();
    await AppPreferences.setAccessToken('token', 'refresh');
  }

  test('the display menu writes ONLY displayCurrency, never the charge currency', () async {
    await signIn();
    final auth = _RecordingAuth();
    final c = _Currency(auth);
    await c.setCurrency('USD');
    expect(c.selectedCurrency.value, 'USD');
    expect(auth.writes, [
      {'currencyPreference': null, 'displayCurrency': 'USD'},
    ]);
    await c.setCurrency('PKR');
    expect(auth.writes.last, {'currencyPreference': null, 'displayCurrency': 'PKR'});
    expect(auth.writes.every((w) => w['currencyPreference'] == null), isTrue);
  });

  test('a guest picking a display currency writes nothing to the server', () async {
    final auth = _RecordingAuth();
    final c = _Currency(auth);
    await c.setCurrency('USD');
    expect(c.selectedCurrency.value, 'USD');
    expect(auth.writes, isEmpty);
  });

  test('the profile request body carries displayCurrency under its own key', () {
    final u = UserModel.fromJson({
      'id': 'u1',
      'name': 'B',
      'email': 'b@x.test',
      'role': 'user',
      'currencyPreference': 'PKR',
      'displayCurrency': 'USD',
    });
    expect(u.currencyPreference, 'PKR'); // charge
    expect(u.displayCurrency, 'USD'); // display
  });

  group('what is shown after login', () {
    test('account display currency wins', () {
      expect(CurrencyController.resolveDisplay(accountDisplay: 'USD', local: 'PKR', accountCharge: 'PKR'), 'USD');
    });
    test('else the choice made on this device', () {
      expect(CurrencyController.resolveDisplay(local: 'USD', accountCharge: 'PKR'), 'USD');
    });
    test('else the charge currency as a default', () {
      expect(CurrencyController.resolveDisplay(accountCharge: 'USD'), 'USD');
    });
    test('unsupported codes are ignored; nothing -> PKR', () {
      expect(CurrencyController.resolveDisplay(accountDisplay: 'AED', accountCharge: 'EUR'), 'PKR');
    });

    test('adoptAccount changes the shown currency only, writes nothing, keeps a local choice', () async {
      final auth = _RecordingAuth();
      final c = _Currency(auth);
      c.adoptAccount(null, 'USD'); // a USD buyer with no display choice sees USD
      expect(c.selectedCurrency.value, 'USD');
      expect(auth.writes, isEmpty);
      await c.setCurrency('PKR'); // guest-style local choice
      c.adoptAccount(null, 'USD'); // account has no display choice: the device choice stays
      expect(c.selectedCurrency.value, 'PKR');
    });
  });

  test('a PKR buyer viewing USD still sees the PKR charge with an Approx. USD line (server rates)', () {
    final c = _Currency(_RecordingAuth());
    c.rates['PKR'] = 276.761271;
    c.rates['USD'] = 1.0;
    c.adoptAccount('USD', 'PKR');
    expect(c.selectedCurrency.value, 'USD');
    // The charge stays PKR; the Approx. line is computed only for display.
    expect(c.convert(3601, 'PKR'), closeTo(13.01, 0.01));
  });
}
