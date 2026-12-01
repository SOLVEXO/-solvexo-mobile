import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Source rules from the final seller sweep: seller code is Luxe only, and
/// nothing on the seller side hints at buying or upgrading while
/// `AppFeatures.digitalPurchases` is false.
Iterable<File> _sellerFiles() sync* {
  final root = Directory('lib/app/modules');
  for (final d in root.listSync().whereType<Directory>()) {
    final name = d.path.split('/').last;
    final seller = name.startsWith('seller') || name == 'add_seller_product' || name == 'edit_seller_product' || name == 'campaign_products' || name == 'ai_studio';
    if (!seller) continue;
    yield* d.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));
  }
}

void main() {
  test('seller code uses no legacy colours, text or button widgets', () {
    final bad = <String>[];
    final rx = RegExp(r'AppColors\.|CustomText\(|CustomTextField\(|\bPrimaryButton\(|\bOutlineButton\(|\bGhostButton\(|(?<![A-Za-z])AppBar\(|AppFontSize\.|Colors\.(red|orange|green|blue|grey|amber)\b');
    for (final f in _sellerFiles()) {
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (lines[i].trimLeft().startsWith('//')) continue;
        if (rx.hasMatch(lines[i])) bad.add('${f.path}:${i + 1}');
      }
    }
    expect(bad, isEmpty, reason: bad.join('\n'));
  });

  test('buy / upgrade / payment wording only lives in files that check digitalPurchases', () {
    final rx = RegExp(r"'[^']*(Upgrade|Buy |Billing|billing|Subscribe|Pay now|payment reminders)[^']*'");
    // Words that are not an offer to buy (route alias, activity-log category, the plan-change kind label).
    const allowed = {
      'seller/utils/seller_link_router.dart',
      'seller_activity_log/widgets/activity_log_tile.dart',
      'seller_platform_plans/widgets/plan_change_preview_sheet.dart',
      'add_seller_product/controllers/add_seller_product_controller.dart',
    };
    final bad = <String>[];
    for (final f in _sellerFiles()) {
      final rel = f.path.replaceFirst('lib/app/modules/', '');
      if (allowed.contains(rel)) continue;
      final text = f.readAsStringSync();
      if (text.contains('digitalPurchases')) continue;
      final lines = text.split('\n');
      for (var i = 0; i < lines.length; i++) {
        if (lines[i].trimLeft().startsWith('//')) continue;
        if (rx.hasMatch(lines[i])) bad.add('$rel:${i + 1}: ${lines[i].trim()}');
      }
    }
    expect(bad, isEmpty, reason: bad.join('\n'));
  });
}
