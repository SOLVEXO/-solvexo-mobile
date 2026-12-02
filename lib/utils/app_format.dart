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
  /// In Urdu a time-of-day is kept as one left-to-right unit ("3:39 PM"),
  /// never "PM 3:39": the date part uses Urdu month names, the time stays LTR.
  static String date(String pattern, DateTime d) {
    if (_locale != 'ur') return DateFormat(pattern, 'en').format(d);
    const time = 'h:mm a';
    if (!pattern.contains(time)) return '$_fsi${DateFormat(pattern, 'ur').format(d)}$_pdi';
    final timeText = ltr(DateFormat(time, 'en').format(d));
    final datePattern = pattern.replaceAll(RegExp(r'[,\s•]*h:mm a'), '').trim();
    if (datePattern.isEmpty) return timeText;
    return '$_fsi${DateFormat(datePattern, 'ur').format(d)}\u060c $timeText$_pdi';
  }

  /// Keeps an identifier such as `#ORD-123` as one left-to-right unit.
  static String ltr(String s) => '$_lri$s$_pdi';
}
