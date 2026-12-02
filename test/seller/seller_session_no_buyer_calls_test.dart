import 'dart:io';

import 'package:book_store_app/app/modules/children/views/for_your_child_rail.dart';
import 'package:book_store_app/app/modules/contact_us/views/contact_us_view.dart';
import 'package:book_store_app/app/modules/home/widgets/continue_learning_card.dart';
import 'package:book_store_app/app/modules/home/widgets/premium_banner.dart';
import 'package:book_store_app/shared_prefrences/app_prefrences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Counts every attempt to open an HTTP connection (and refuses it).
class _CountingOverrides extends HttpOverrides {
  int attempts = 0;
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    attempts++;
    throw const SocketException('blocked in test');
  }
}

Future<void> _signIn(String role) async {
  await AppPreferences.setTokens(accessToken: 'a', refreshToken: 'r');
  await AppPreferences.saveUserData(userId: 'u1', name: 'N', email: 'n@edudeen.test', role: role);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _CountingOverrides http;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    http = _CountingOverrides();
    HttpOverrides.global = http;
  });
  tearDown(() => HttpOverrides.global = null);

  test('isBuyerSession: false signed out and as a seller, true as a buyer', () async {
    expect(await AppPreferences.isBuyerSession(), isFalse);
    await _signIn('seller');
    expect(await AppPreferences.isBuyerSession(), isFalse);
    await _signIn('user');
    expect(await AppPreferences.isBuyerSession(), isTrue);
  });

  Future<void> pumpBuyerOnlyWidgets(WidgetTester t) async {
    await t.pumpWidget(const GetMaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: Column(children: [PremiumBanner(), ContinueLearningCard(), ForYourChildRail(), SizedBox(height: 300, child: ContactUsView())]),
        ),
      ),
    ));
    await t.pump(const Duration(milliseconds: 500));
    await t.pump(const Duration(milliseconds: 500));
  }

  testWidgets('a seller session makes no buyer-only call (children, courses/mine, premium/me)', (t) async {
    await _signIn('seller');
    await pumpBuyerOnlyWidgets(t);
    expect(http.attempts, 0);
  });

  testWidgets('control: a buyer session does make them', (t) async {
    await _signIn('user');
    await pumpBuyerOnlyWidgets(t);
    expect(http.attempts, greaterThan(0));
  });
}
