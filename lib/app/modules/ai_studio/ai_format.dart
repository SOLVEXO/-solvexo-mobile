import 'package:book_store_app/app/data/models/ai_studio/ai_generation_model.dart';
import 'package:intl/intl.dart';

/// Display helpers for AI Studio rows. Pure functions (unit-tested): they only
/// reword fields the server already sent; no figure is computed here.
class AiFormat {
  AiFormat._();

  /// `new_arrival` -> `New arrival`.
  static String sentence(String raw) {
    final words = raw.split('_').where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return raw;
    final text = words.join(' ');
    return text[0].toUpperCase() + text.substring(1);
  }

  /// "Today, 2:05 PM" / "Yesterday" / "22 Nov" / "22 Nov 2025".
  static String when(DateTime? at, {DateTime? now}) {
    if (at == null) return '';
    final local = at.toLocal();
    final today = now ?? DateTime.now();
    final day = DateTime(local.year, local.month, local.day);
    final dayNow = DateTime(today.year, today.month, today.day);
    final diff = dayNow.difference(day).inDays;
    if (diff == 0) return 'Today, ${DateFormat('h:mm a').format(local)}';
    if (diff == 1) return 'Yesterday';
    if (local.year == today.year) return DateFormat('d MMM').format(local);
    return DateFormat('d MMM y').format(local);
  }

  static String credits(int n) => n == 1 ? '1 credit' : '$n credits';

  /// done / failed / running, in the words sellers see.
  static String statusLabel(String status) => switch (status) {
        'succeeded' => 'Done',
        'failed' => 'Failed',
        _ => 'Running',
      };

  /// What the generation was about, from its own input (null when unknown).
  static String? subject(AiGenerationModel g) {
    String? str(String key) {
      final v = g.input[key];
      if (v == null) return null;
      final t = v.toString().trim();
      return t.isEmpty ? null : t;
    }

    switch (g.toolType) {
      case 'listing_writer':
        return str('productType');
      case 'seo_booster':
        return str('title');
      case 'email_campaigns':
        final goal = str('campaignGoal');
        return goal == null ? null : sentence(goal);
      case 'worksheet_builder':
        final parts = [str('subject'), str('gradeLevel')].whereType<String>().toList();
        return parts.isEmpty ? null : parts.join(' · ');
      case 'price_optimizer':
        return str('attributes');
      case 'image_enhancer':
        final t = str('enhancementType');
        return t == null ? null : sentence(t);
      default:
        return null;
    }
  }

  /// Label / value pairs shown on the generation detail, only for fields that
  /// have a value.
  static List<(String, String)> inputRows(AiGenerationModel g) {
    final rows = <(String, String)>[];
    void add(String label, Object? v) {
      if (v == null) return;
      final t = v is List ? v.map((e) => e.toString()).join(', ') : v.toString();
      if (t.trim().isEmpty) return;
      rows.add((label, t.trim()));
    }

    final i = g.input;
    switch (g.toolType) {
      case 'listing_writer':
        add('Product type', i['productType']);
        add('Tone', i['tone'] == null ? null : sentence(i['tone'].toString()));
        add('Keywords', i['keywords']);
      case 'seo_booster':
        add('Title', i['title']);
        add('Current tags', i['currentTags']);
      case 'email_campaigns':
        add('Goal', i['campaignGoal'] == null ? null : sentence(i['campaignGoal'].toString()));
        add('Tone', i['tone'] == null ? null : sentence(i['tone'].toString()));
      case 'worksheet_builder':
        add('Subject', i['subject']);
        add('Grade level', i['gradeLevel']);
        add('Topics', i['topics']);
        add('Questions', i['questionCount']);
        if (i['includeAnswerKey'] != null) add('Answer key', i['includeAnswerKey'] == true ? 'Included' : 'Not included');
      case 'price_optimizer':
        add('Attributes', i['attributes']);
      case 'image_enhancer':
        add('Enhancement', i['enhancementType'] == null ? null : sentence(i['enhancementType'].toString()));
    }
    return rows;
  }
}
