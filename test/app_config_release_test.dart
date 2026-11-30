import 'package:book_store_app/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Digital purchases stay OFF in release builds. A local debug override to
  // look at hidden screens must never be committed.
  test('AppFeatures.digitalPurchases is false by default', () {
    expect(AppFeatures.digitalPurchases, isFalse);
  });
}
