import 'package:book_store_app/app/components/route_args_guard.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

void main() {
  // Screens that need data from the previous screen. Opened with nothing
  // (a restored route, a stray link) they must show the error state, never throw.
  const guarded = [
    Routes.refundRequestView,
    Routes.faqDetailView,
    Routes.newPasswordView,
    Routes.sellerOrderDetail,
    Routes.editSellerProduct,
    Routes.aiStudioGenerationDetail,
  ];

  for (final route in guarded) {
    testWidgets('$route without arguments: error state with Back, no exception', (t) async {
      Get.reset();
      await t.pumpWidget(ResponsiveSizer(
        builder: (_, __, ___) => GetMaterialApp(
          home: Scaffold(body: Builder(builder: (c) => TextButton(onPressed: () => Get.toNamed(route), child: const Text('open')))),
          getPages: AppPages.routes,
        ),
      ));
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(find.byKey(const Key('missingArgsBack')), findsOneWidget);
      // Back returns to the previous screen.
      await t.tap(find.byKey(const Key('missingArgsBack')));
      await t.pumpAndSettle();
      expect(find.text('open'), findsOneWidget);
      expect(t.takeException(), isNull);
    });

    testWidgets('$route with the wrong kind of arguments: same error state', (t) async {
      Get.reset();
      await t.pumpWidget(ResponsiveSizer(
        builder: (_, __, ___) => GetMaterialApp(
          home: Scaffold(body: Builder(builder: (c) => TextButton(onPressed: () => Get.toNamed(route, arguments: 42), child: const Text('open')))),
          getPages: AppPages.routes,
        ),
      ));
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(find.byKey(const Key('missingArgsBack')), findsOneWidget);
    });
  }

  testWidgets('new password: a map missing the code is rejected too', (t) async {
    Get.reset();
    await t.pumpWidget(ResponsiveSizer(
      builder: (_, __, ___) => GetMaterialApp(
        home: Scaffold(body: Builder(builder: (c) => TextButton(onPressed: () => Get.toNamed(Routes.newPasswordView, arguments: {'email': 'a@b.c'}), child: const Text('open')))),
        getPages: AppPages.routes,
      ),
    ));
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('missingArgsBack')), findsOneWidget);
  });

  testWidgets('the guard builds the real screen when the data is there', (t) async {
    await t.pumpWidget(const GetMaterialApp(home: RouteArgsGuard(valid: _yes, child: _real)));
    expect(find.text('real screen'), findsOneWidget);
    expect(find.byKey(const Key('missingArgsBack')), findsNothing);
  });
}

bool _yes() => true;
Widget _real() => const Text('real screen');
