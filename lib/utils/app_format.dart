import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Locale-aware dates and bidi-safe fragments, so mixed text (dates, order
/// numbers) reads correctly inside Urdu (RTL) paragraphs.
class AppFormat {
  AppFormat._();

  static final _lri = String.fromCharCode(0x2066); // left-to-right isolate
  static final _fsi = String.fromCharCode(0x2068); // first-strong isolate
  static final _pdi = String.fromCharCode(0x2069); // pop directional isolate

  static String get _locale => Get.locale?.languageCode == 'ur' ? 'ur' : 'en';

  /// `pattern` formatted in the app language and isolated, so the surrounding
  /// paragraph direction cannot reorder its parts ("25 Nov, 3:36 PM").
  static String date(String pattern, DateTime d) {
    final text = DateFormat(pattern, _locale).format(d);
    return _locale == 'ur' ? '$_fsi$text$_pdi' : text;
  }

  /// Keeps an identifier such as `#ORD-123` as one left-to-right unit.
  static String ltr(String s) => '$_lri$s$_pdi';
}
