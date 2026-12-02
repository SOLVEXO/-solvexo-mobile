import 'package:book_store_app/core/design/luxe_overlays.dart';
import 'package:book_store_app/utils/custom_alert_dialog_util.dart';
import 'package:book_store_app/utils/toast_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Widget _app(Widget body, {double scale = 1}) => GetMaterialApp(
      builder: (c, w) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
      home: Scaffold(body: body),
    );

void main() {
  testWidgets('LuxeDialog: confirm returns true, cancel false; destructive shows both buttons', (t) async {
    bool? result;
    await t.pumpWidget(_app(Builder(builder: (c) => TextButton(onPressed: () async => result = await LuxeDialog.show(title: 'Delete?', message: 'Sure?', confirmLabel: 'Delete', kind: LuxeDialogKind.destructive), child: const Text('go')))));
    await t.tap(find.text('go'));
    await t.pumpAndSettle();
    expect(find.text('Delete?'), findsOneWidget);
    await t.tap(find.byKey(const Key('dialogCancel')));
    await t.pumpAndSettle();
    expect(result, isFalse);
    await t.tap(find.text('go'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('dialogConfirm')));
    await t.pumpAndSettle();
    expect(result, isTrue);
  });

  testWidgets('LuxeDialog alert (no cancel) at text scale 1.3 does not overflow', (t) async {
    await t.pumpWidget(_app(Builder(builder: (c) => TextButton(onPressed: () => LuxeDialog.show(icon: Icons.info_outline, title: 'A fairly long dialog title that wraps', message: 'A longer body text that should wrap over several lines without any overflow at all.', cancelLabel: null), child: const Text('go'))), scale: 1.3));
    await t.tap(find.text('go'));
    await t.pump(const Duration(milliseconds: 500)); // the gold sheen never settles
    expect(find.byKey(const Key('dialogCancel')), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('showCustomDialog: DELETE confirmation keeps confirm disabled until typed', (t) async {
    var done = 0;
    await t.pumpWidget(_app(Builder(builder: (c) => TextButton(onPressed: () => showCustomDialog(title: 'Delete account', content: 'Type DELETE', requireDeleteConfirmation: true, onRightButtonTap: () => done++), child: const Text('go')))));
    await t.tap(find.text('go'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('dialogConfirm')));
    await t.pump(const Duration(milliseconds: 300));
    expect(done, 0);
    await t.enterText(find.byType(TextField), 'delete');
    await t.pump();
    await t.tap(find.byKey(const Key('dialogConfirm')));
    await t.pump(const Duration(milliseconds: 300));
    expect(done, 1);
  });

  testWidgets('LuxeSheet shows title and child, and scrolls when tall (no overflow)', (t) async {
    await t.pumpWidget(_app(Builder(builder: (c) => TextButton(onPressed: () => LuxeSheet.show(title: 'Sort by', child: Column(children: [for (var i = 0; i < 30; i++) Text('row $i')])), child: const Text('go')))));
    await t.tap(find.text('go'));
    await t.pumpAndSettle();
    expect(find.text('Sort by'), findsOneWidget);
    expect(find.text('row 0'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('ToastUtil: success and error toasts show the message', (t) async {
    await t.pumpWidget(_app(Builder(builder: (c) => Column(children: [TextButton(onPressed: () => ToastUtil.showToast('Saved'), child: const Text('ok')), TextButton(onPressed: () => ToastUtil.showToast('Failed', error: true), child: const Text('err'))]))));
    await t.tap(find.text('ok'));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Saved'), findsOneWidget);
    await t.tap(find.text('err'));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Failed'), findsOneWidget);
    await t.pump(const Duration(seconds: 3));
  });
}
