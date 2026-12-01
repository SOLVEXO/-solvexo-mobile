import 'package:book_store_app/app/modules/ai_studio/widgets/ai_luxe_widgets.dart';
import 'package:book_store_app/app/modules/seller/utils/store_currency.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/utils/money.dart';
import 'package:book_store_app/utils/toast_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Renders a generation's `output` map — switches on `toolType` since each
/// tool has a different, known shape. Shared by the tool generate screens
/// (fresh result), the generation-detail screen (historical result) and the
/// buyer's free worksheet trial.
class GenerationOutputView extends StatelessWidget {
  final String toolType;
  final Map<String, dynamic> output;

  const GenerationOutputView({super.key, required this.toolType, required this.output});

  @override
  Widget build(BuildContext context) {
    final body = switch (toolType) {
      'listing_writer' => _ListingWriterOutput(output: output),
      'seo_booster' => _SeoBoosterOutput(output: output),
      'email_campaigns' => _EmailCampaignOutput(output: output),
      'worksheet_builder' => _WorksheetOutput(output: output),
      'price_optimizer' => _PriceOptimizerOutput(output: output),
      'image_enhancer' => _ImageOutput(output: output),
      _ => const SizedBox.shrink(),
    };
    // The API labels output it made without an AI provider (local sample).
    if (output['isSample'] == true) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SellerNoteCard(
            key: const Key('aiSampleNote'),
            text: (output['sampleNotice'] as String?) ?? 'Sample output. AI is not configured on this server.',
            icon: Icons.science_outlined,
            tone: LuxeTone.blue,
          ),
          const SizedBox(height: 12),
          body,
        ],
      );
    }
    return body;
  }
}

// ── shared building blocks ───────────────────────────────────────────────────

void _copy(String label, String text) {
  Clipboard.setData(ClipboardData(text: text));
  ToastUtil.showToast('$label copied');
}

/// One labelled block of output with a Copy action (44 px target).
class AiOutputCard extends StatelessWidget {
  final String label;
  final Widget child;
  final String? copyText;

  const AiOutputCard({super.key, required this.label, required this.child, this.copyText});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SizedBox(
        width: double.infinity,
        child: LuxeSurface(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 6, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: AiEyebrow(label)),
                  if (copyText != null && copyText!.isNotEmpty)
                    Semantics(
                      button: true,
                      label: 'Copy $label',
                      child: GestureDetector(
                        key: Key('copy_$label'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _copy(label, copyText!),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: 44, minWidth: 44),
                          child: Center(child: LuxeBadge('Copy', tone: LuxeTone.muted, icon: Icons.copy_rounded)),
                        ),
                      ),
                    )
                  else
                    const SizedBox(height: 44),
                ],
              ),
              Padding(padding: const EdgeInsetsDirectional.only(end: 10), child: child),
            ],
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Text(text, style: TextStyle(fontSize: 14, height: 1.6, color: cs.onSurface));
  }
}

class _TextCard extends StatelessWidget {
  const _TextCard({required this.label, required this.value, this.copyable = true});
  final String label;
  final String value;
  final bool copyable;

  @override
  Widget build(BuildContext context) {
    // A field the model left empty is not shown.
    if (value.trim().isEmpty) return const SizedBox.shrink();
    return AiOutputCard(label: label, copyText: copyable ? value : null, child: _Body(value));
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text, {this.verified = false, this.estimate = false});
  final String text;
  final bool verified;
  final bool estimate;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: verified ? Luxe.gold.withValues(alpha: .16) : cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: verified ? Luxe.gold.withValues(alpha: .5) : cs.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(text, style: TextStyle(fontSize: 13, color: cs.onSurface))),
          if (estimate) ...[
            const SizedBox(width: 5),
            Icon(Icons.psychology_alt_outlined, size: 14, color: cs.onSurfaceVariant),
          ],
        ],
      ),
    );
  }
}

class _LowConfidenceBanner extends StatelessWidget {
  final String text;
  const _LowConfidenceBanner({this.text = 'Low confidence — limited data was available for this result.'});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SellerNoteCard(text: text, icon: Icons.info_outline_rounded, tone: LuxeTone.warn),
    );
  }
}

// ── Listing Writer ───────────────────────────────────────────────────────────

class _ListingWriterOutput extends StatelessWidget {
  final Map<String, dynamic> output;
  const _ListingWriterOutput({required this.output});

  @override
  Widget build(BuildContext context) {
    final tags = (output['suggestedTags'] as List? ?? []).map((e) => e.toString()).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _TextCard(label: 'Title', value: (output['title'] ?? '').toString()),
        _TextCard(label: 'Description', value: (output['description'] ?? '').toString()),
        if (tags.isNotEmpty)
          AiOutputCard(
            label: 'Tags',
            copyText: tags.join(', '),
            child: Wrap(spacing: 8, runSpacing: 8, children: [for (final t in tags) _Pill(t)]),
          ),
      ],
    );
  }
}

// ── SEO Booster ───────────────────────────────────────────────────────────────

class _SeoBoosterOutput extends StatelessWidget {
  final Map<String, dynamic> output;
  const _SeoBoosterOutput({required this.output});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tags = (output['optimizedTags'] as List? ?? []).cast<Map>();
    final lowConfidence = output['lowConfidence'] == true;
    final names = tags.map((t) => (t['tag'] ?? '').toString()).where((t) => t.isNotEmpty).toList();
    final hasEstimate = tags.any((t) => t['isVerifiedData'] != true);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (lowConfidence) const _LowConfidenceBanner(text: 'No keyword research data was available — tags are general best-practice suggestions.'),
        _TextCard(label: 'Optimized title', value: (output['optimizedTitle'] ?? '').toString()),
        if (tags.isNotEmpty)
          AiOutputCard(
            label: 'Optimized tags',
            copyText: names.join(', '),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final t in tags) _Pill((t['tag'] ?? '').toString(), verified: t['isVerifiedData'] == true, estimate: t['isVerifiedData'] != true),
                  ],
                ),
                if (hasEstimate) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.psychology_alt_outlined, size: 14, color: cs.onSurfaceVariant),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text('AI estimate, not verified search-volume data', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        if ((output['rankingNotes'] as String?)?.isNotEmpty == true)
          _TextCard(label: 'Ranking notes', value: output['rankingNotes'].toString(), copyable: false),
      ],
    );
  }
}

// ── Email Campaigns ──────────────────────────────────────────────────────────

class _EmailCampaignOutput extends StatelessWidget {
  final Map<String, dynamic> output;
  const _EmailCampaignOutput({required this.output});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _TextCard(label: 'Subject', value: (output['subject'] ?? '').toString()),
        _TextCard(label: 'Preview text', value: (output['previewText'] ?? '').toString()),
        _TextCard(label: 'Body', value: (output['body'] ?? '').toString()),
      ],
    );
  }
}

// ── Worksheet Builder ────────────────────────────────────────────────────────

class _WorksheetOutput extends StatelessWidget {
  final Map<String, dynamic> output;
  const _WorksheetOutput({required this.output});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final sections = (output['sections'] as List? ?? []).cast<Map>();
    final title = (output['title'] ?? '').toString();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(title, style: TextStyle(fontFamily: Luxe.serif, fontSize: 20, fontWeight: FontWeight.w600, color: cs.onSurface)),
          ),
        for (int i = 0; i < sections.length; i++) _WorksheetSection(index: i + 1, section: sections[i]),
      ],
    );
  }
}

class _WorksheetSection extends StatelessWidget {
  final int index;
  final Map section;
  const _WorksheetSection({required this.index, required this.section});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final questions = (section['questions'] as List? ?? []).cast<Map>();
    final instructions = (section['instructions'] ?? '').toString();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SizedBox(
        width: double.infinity,
        child: LuxeSurface(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AiEyebrow('Section $index'),
              if (instructions.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(instructions, style: TextStyle(fontSize: 13, height: 1.4, color: cs.onSurfaceVariant)),
              ],
              const SizedBox(height: 10),
              for (int q = 0; q < questions.length; q++) _WorksheetQuestion(index: q + 1, question: questions[q]),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorksheetQuestion extends StatelessWidget {
  final int index;
  final Map question;
  const _WorksheetQuestion({required this.index, required this.question});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final choices = (question['choices'] as List? ?? []).map((e) => e.toString()).toList();
    final answer = question['answer']?.toString();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$index. ${(question['prompt'] ?? '').toString()}', style: TextStyle(fontSize: 14, height: 1.4, fontWeight: FontWeight.w600, color: cs.onSurface)),
          if (choices.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 14, top: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [for (final c in choices) Text('• $c', style: TextStyle(fontSize: 13, height: 1.5, color: cs.onSurfaceVariant))],
              ),
            ),
          if (answer != null && answer.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 14, top: 4),
              child: Text('Answer: $answer', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF17A07A))),
            ),
        ],
      ),
    );
  }
}

// ── Price Optimizer ──────────────────────────────────────────────────────────

class _PriceOptimizerOutput extends StatelessWidget {
  final Map<String, dynamic> output;
  const _PriceOptimizerOutput({required this.output});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final suggested = output['suggestedPrice'];
    final min = output['suggestedPriceMin'];
    final max = output['suggestedPriceMax'];
    final sampleSize = output['comparableListingsSampleSize'];
    final lowConfidence = output['lowConfidence'] == true;
    final externalNote = output['externalMarketNote'] as String?;
    // Display only: the API's own currency when it sends one, else the store's.
    final cur = output['currency']?.toString();
    String money(dynamic v) {
      final n = v is num ? v : num.tryParse('$v');
      if (n == null) return '$v';
      return cur != null && cur.isNotEmpty ? Money.format(n, cur) : StoreCurrency.format(n);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (lowConfidence) const _LowConfidenceBanner(),
        if (suggested != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SizedBox(
              width: double.infinity,
              child: LuxeSurface(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AiEyebrow('Suggested price'),
                    const SizedBox(height: 8),
                    Text(money(suggested), key: const Key('aiSuggestedPrice'), style: TextStyle(fontFamily: Luxe.serif, fontSize: 36, height: 1.1, fontWeight: FontWeight.w600, color: cs.onSurface)),
                    if (min != null && max != null) ...[
                      const SizedBox(height: 8),
                      Text('Range: ${money(min)} – ${money(max)}', style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
                    ],
                  ],
                ),
              ),
            ),
          ),
        if (sampleSize != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Based on $sampleSize comparable listing${sampleSize == 1 ? '' : 's'} on this marketplace',
              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
            ),
          ),
        if ((output['explanation'] as String?)?.isNotEmpty == true)
          _TextCard(label: 'Why', value: output['explanation'].toString(), copyable: false),
        if (externalNote != null && externalNote.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SellerNoteCard(text: externalNote, icon: Icons.public_rounded, tone: LuxeTone.blue),
          ),
      ],
    );
  }
}

// ── Image Enhancer ───────────────────────────────────────────────────────────

class _ImageOutput extends StatelessWidget {
  final Map<String, dynamic> output;
  const _ImageOutput({required this.output});

  @override
  Widget build(BuildContext context) {
    final note = output['note'] as String?;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AiBeforeAfter(beforeUrl: output['originalImageUrl'] as String?, afterUrl: output['enhancedImageUrl'] as String?),
        if (note != null && note.isNotEmpty) ...[
          const SizedBox(height: 12),
          SellerNoteCard(text: note, icon: Icons.info_outline_rounded),
        ],
      ],
    );
  }
}
