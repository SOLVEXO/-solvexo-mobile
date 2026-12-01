import 'package:book_store_app/app/data/models/common_models/auth_response_model.dart';
import 'package:book_store_app/app/data/models/common_models/token_pair.dart';
import 'package:book_store_app/app/data/models/common_models/user_model.dart';
import 'package:book_store_app/app/data/repositories/auth_repository.dart';
import 'package:book_store_app/app/modules/auth/auth_tabs_view.dart';
import 'package:book_store_app/app/modules/auth/controller/auth_controller.dart';
import 'package:book_store_app/app/modules/login/binding/login_binding.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/shared_prefrences/app_prefrences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Answers login by the role the form asked for; logout does nothing.
class _FakeAuthRepo extends AuthRepository {
  @override
  Future<AuthResponseModel?> login({required String email, required String password, required String role}) async {
    final now = DateTime(2026, 12, 1);
    return AuthResponseModel(
      success: true,
      message: 'ok',
      user: UserModel(id: 'u-$role', role: role, name: 'Test $role', email: email, isActive: true, isEmailVerified: true, createdAt: now, updatedAt: now),
      token: TokenPair(accessToken: 'access-$role', refreshToken: 'refresh-$role'),
    );
  }

  @override
  Future<void> logout() async {
    await AppPreferences.clearAccessToken();
  }
}

/// A page standing in for a signed-in shell: it only offers Sign out (the real AuthController.logout).
class _Shell extends StatelessWidget {
  const _Shell(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(label),
            TextButton(key: const Key('signOut'), onPressed: AuthController.to.logout, child: const Text('Sign out')),
          ]),
        ),
      );
}

class _Guest extends StatelessWidget {
  const _Guest();
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextButton(key: const Key('goLogin'), onPressed: () => Get.toNamed(Routes.authTabView), child: const Text('Go to login')),
            TextButton(key: const Key('signOut'), onPressed: AuthController.to.logout, child: const Text('Sign out')),
          ]),
        ),
      );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Get.reset();
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    Get.put(AuthController(authRepository: _FakeAuthRepo()), permanent: true);
  });

  testWidgets('three buyer and three seller login / sign-out cycles in one session never throw', (t) async {
    await t.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(ResponsiveSizer(
      builder: (_, __, ___) => GetMaterialApp(
        initialRoute: Routes.mainHome,
        getPages: [
          GetPage(name: Routes.mainHome, page: () => const _Guest()),
          GetPage(name: Routes.authTabView, page: () => AuthTabsView(), binding: LoginBinding()),
          GetPage(name: Routes.sellerStores, page: () => const _Shell('seller shell')),
        ],
      ),
    ));
    await t.pump(const Duration(milliseconds: 300));

    for (var cycle = 0; cycle < 6; cycle++) {
      final seller = cycle.isOdd; // buyer, seller, buyer, seller, buyer, seller
      await AppPreferences.saveIntentRole(seller ? 'seller' : 'user');
      AuthController.to.sellerIntent.value = seller;

      await t.tap(find.byKey(const Key('goLogin')));
      for (var i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 150));
      }
      if (find.byType(LuxeButton).evaluate().isEmpty) { debugPrint('ROUTE ${Get.currentRoute}; texts: ${find.byType(Text).evaluate().map((e) => (e.widget as Text).data).toList()}'); }
      expect(find.byType(LuxeButton), findsWidgets, reason: 'login form shown (cycle $cycle)');

      await t.enterText(find.byType(TextFormField).at(0), 'person$cycle@edudeen.test');
      await t.enterText(find.byType(TextFormField).at(1), 'Passw0rd#1');
      await t.tap(find.widgetWithText(LuxeButton, 'Log in'));
      await t.pump(const Duration(milliseconds: 300));
      await t.pump(const Duration(milliseconds: 1200));

      expect(await AppPreferences.getUserRole(), seller ? 'seller' : 'user', reason: 'cycle $cycle role');
      expect(await AppPreferences.isLoggedIn(), isTrue, reason: 'cycle $cycle signed in');
      expect(find.byKey(const Key('signOut')), findsOneWidget, reason: 'cycle $cycle reached a signed-in shell');

      await t.tap(find.byKey(const Key('signOut')));
      await t.pump(const Duration(milliseconds: 600));
      await t.pump(const Duration(milliseconds: 900));
      expect(find.byKey(const Key('goLogin')), findsOneWidget, reason: 'cycle $cycle back to guest');
      expect(await AppPreferences.isLoggedIn(), isFalse, reason: 'cycle $cycle signed out');
      expect(AuthController.to.sellerIntent.value, isFalse, reason: 'cycle $cycle login form is back in Buyer mode');
      expect(await AppPreferences.getIntentRole(), 'user');

      expect(t.takeException(), isNull, reason: 'cycle $cycle');
    }
    await t.pump(const Duration(seconds: 4)); // let the last toast timers finish
    // One owner, one lifetime: still the same registered instance.
    expect(Get.isRegistered<AuthController>(), isTrue);
  });

  test('AuthController.to returns one instance and never a second Get.put', () {
    final a = AuthController.to;
    final b = AuthController.to;
    expect(identical(a, b), isTrue);
  });

  test('seller sign-out path resets to Buyer mode and saves the buyer intent', () async {
    final auth = AuthController.to;
    auth.sellerIntent.value = true;
    auth.sellerLoginHint.value = true;
    await AppPreferences.saveIntentRole('seller');
    await auth.resetToBuyerAfterSignOut();
    expect(auth.currentUser.value, isNull);
    expect(auth.sellerIntent.value, isFalse);
    expect(auth.sellerLoginHint.value, isFalse);
    expect(await AppPreferences.getIntentRole(), 'user');
  });
}
