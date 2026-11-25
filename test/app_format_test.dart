import 'package:flutter/widgets.dart' show Locale;
import 'package:book_store_app/utils/app_format.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('ur'));

  test('English keeps the plain pattern', () {
    Get.locale = const Locale('en');
    expect(AppFormat.date('d MMM, h:mm a', DateTime(2026, 11, 25, 15, 39)), '25 Nov, 3:39 PM');
  });

  test('Urdu: time stays one LTR unit "3:39 PM", never "PM 3:39"', () {
    Get.locale = const Locale('ur');
    final out = AppFormat.date('d MMM, h:mm a', DateTime(2026, 11, 25, 15, 39));
    expect(out.contains('3:39 PM'), isTrue);
    expect(out.contains('PM 3:39'), isFalse);
    final time = AppFormat.date('h:mm a', DateTime(2026, 11, 25, 15, 39));
    expect(time.contains('3:39 PM'), isTrue);
  });

  test('ltr() isolates an identifier', () {
    final out = AppFormat.ltr('#ORD-1');
    expect(out.contains('#ORD-1'), isTrue);
    expect(out.length, '#ORD-1'.length + 2);
  });
}
