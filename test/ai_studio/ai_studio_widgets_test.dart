import 'package:book_store_app/app/data/models/ai_studio/ai_credits_overview_model.dart';
import 'package:book_store_app/app/data/models/ai_studio/ai_generation_model.dart';
import 'package:book_store_app/app/modules/ai_studio/ai_format.dart';
import 'package:book_store_app/app/modules/ai_studio/ai_tool_meta.dart';
import 'package:book_store_app/app/modules/ai_studio/controllers/ai_generate_handling_mixin.dart';
import 'package:book_store_app/app/modules/ai_studio/views/ai_studio_history_view.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/ai_credits_card.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/ai_luxe_widgets.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/ai_tool_grid_card.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/generation_output_view.dart';
import 'package:book_store_app/config/app_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Widget _host(Widget c, {double scale = 1.0, double width = 390}) => GetMaterialApp(
      home: MediaQuery(
        data: MediaQueryData(size: Size(width, 844), textScaler: TextScaler.linear(scale)),
        child: Scaffold(body: SingleChildScrollView(child: Padding(padding: const EdgeInsets.all(16), child: c))),
      ),
    );

AiCreditsOverviewModel _credits({int balance = 25, int allowance = 200, int used = 160, DateTime? reset}) => AiCreditsOverviewModel(
      balance: balance,
      monthlyAllowance: allowance,
      lastResetAt: reset,
      toolCosts: const {'listing_writer': 5, 'worksheet_builder': 10},
      usedThisMonth: used,
      usageByTool: const [],
      transactions: const [],
    );

AiGenerationModel _gen(String tool, String status, {Map<String, dynamic> input = const {}, int credits = 0, DateTime? at}) => AiGenerationModel(
      id: 'g1',
      sessionId: 's1',
      toolType: tool,
      status: status,
      input: input,
      creditsCharged: credits,
      createdAt: at,
    );

Color? _fillColor(WidgetTester t) {
  final box = t.widget<DecoratedBox>(find.byKey(const Key('aiUsageFill')));
  return (box.decoration as BoxDecoration).color;
}

class _FakeTool extends GetxController with AiGenerateHandlingMixin {
  @override
  String get storeId => '';
}

void main() {
  group('AiFormat', () {
    test('sentence, credits, status', () {
      expect(AiFormat.sentence('new_arrival'), 'New arrival');
      expect(AiFormat.sentence('background_cleanup'), 'Background cleanup');
      expect(AiFormat.credits(1), '1 credit');
      expect(AiFormat.credits(5), '5 credits');
      expect(AiFormat.statusLabel('succeeded'), 'Done');
      expect(AiFormat.statusLabel('failed'), 'Failed');
      expect(AiFormat.statusLabel('processing'), 'Running');
    });

    test('when: today, yesterday, this year, other year', () {
      final now = DateTime(2026, 12, 1, 15, 0);
      expect(AiFormat.when(DateTime(2026, 12, 1, 9, 5), now: now), 'Today, 9:05 AM');
      expect(AiFormat.when(DateTime(2026, 11, 30, 20), now: now), 'Yesterday');
      expect(AiFormat.when(DateTime(2026, 11, 22, 8), now: now), '22 Nov');
      expect(AiFormat.when(DateTime(2025, 3, 2, 8), now: now), '2 Mar 2025');
      expect(AiFormat.when(null), '');
    });

    test('subject comes from the generation input only', () {
      expect(AiFormat.subject(_gen('listing_writer', 'succeeded', input: {'productType': 'Maths workbook'})), 'Maths workbook');
      expect(AiFormat.subject(_gen('worksheet_builder', 'succeeded', input: {'subject': 'Maths', 'gradeLevel': 'Grade 4'})), 'Maths · Grade 4');
      expect(AiFormat.subject(_gen('email_campaigns', 'succeeded', input: {'campaignGoal': 'new_arrival'})), 'New arrival');
      expect(AiFormat.subject(_gen('price_optimizer', 'succeeded')), isNull);
    });

    test('inputRows skips empty values', () {
      final rows = AiFormat.inputRows(_gen('worksheet_builder', 'succeeded', input: {
        'subject': 'Maths',
        'gradeLevel': '',
        'topics': ['fractions', 'decimals'],
        'questionCount': 5,
        'includeAnswerKey': true,
      }));
      expect(rows, [('Subject', 'Maths'), ('Topics', 'fractions, decimals'), ('Questions', '5'), ('Answer key', 'Included')]);
    });
  });

  group('AiCreditsCard', () {
    for (final scale in [1.0, 1.3]) {
      testWidgets('meter is gold below 80%, amber at 80%, red at 100% (scale $scale)', (t) async {
        const gold = Color(0xFFD4AC00), amber = Color(0xFFF2A93B), red = Color(0xFFFF6B81);
        Future<void> show(int used) async {
          await t.pumpWidget(_host(AiCreditsCard(credits: _credits(used: used), onBuyCredits: () {}), scale: scale));
          await t.pump(const Duration(milliseconds: 700));
        }

        await show(158); // 79%
        expect(_fillColor(t), gold);
        expect(find.text('Running low'), findsNothing);
        await show(160); // 80%
        expect(_fillColor(t), amber);
        expect(find.text('Running low'), findsOneWidget);
        await show(200); // 100%
        expect(_fillColor(t), red);
        expect(find.text('All used'), findsOneWidget);
        expect(t.takeException(), isNull);
      });
    }

    testWidgets('shows the server numbers, last reset date, and counts the balance up', (t) async {
      await t.pumpWidget(_host(AiCreditsCard(credits: _credits(reset: DateTime(2026, 12, 1, 12)), onBuyCredits: () {})));
      await t.pump(const Duration(milliseconds: 700));
      expect(find.text('25'), findsOneWidget);
      expect(find.text('160 of 200 used this month'), findsOneWidget);
      expect(find.text('Last reset 1 Dec'), findsOneWidget);
    });

    testWidgets('hides the reset line when the server sent no date, and the meter when there is no allowance', (t) async {
      await t.pumpWidget(_host(AiCreditsCard(credits: _credits(allowance: 0, used: 0, balance: 0), onBuyCredits: () {})));
      await t.pump(const Duration(milliseconds: 700));
      expect(find.byKey(const Key('aiUsageMeter')), findsNothing);
      expect(find.textContaining('Last reset'), findsNothing);
      expect(find.text('No monthly allowance on your plan.'), findsOneWidget);
    });

    testWidgets('Buy more credits stays hidden while digital purchases are off', (t) async {
      expect(AppFeatures.digitalPurchases, isFalse);
      await t.pumpWidget(_host(AiCreditsCard(credits: _credits(), onBuyCredits: () {})));
      await t.pump(const Duration(milliseconds: 700));
      expect(find.byKey(const Key('aiBuyCredits')), findsNothing);
      expect(find.textContaining('Buy'), findsNothing);
    });

    test('ratio is null without an allowance and clamped to 1', () {
      expect(aiUsageRatio(_credits(allowance: 0)), isNull);
      expect(aiUsageRatio(_credits(used: 400)), 1.0);
      expect(aiUsageLevel(.79), AiUsageLevel.normal);
      expect(aiUsageLevel(.8), AiUsageLevel.high);
      expect(aiUsageLevel(1), AiUsageLevel.full);
    });
  });

  group('state cards', () {
    testWidgets('plan-locked card: plain sentence, no Upgrade button, no payment hint', (t) async {
      await t.pumpWidget(_host(const AiPlanLockedCard(title: 'Email Campaigns is not on your plan', message: 'Upgrade to Pro for \$29/month')));
      expect(find.text("This feature isn't included in your current plan."), findsOneWidget);
      expect(find.textContaining('Upgrade'), findsNothing);
      expect(find.textContaining('\$'), findsNothing);
      expect(find.byType(InkWell), findsNothing);
    });

    testWidgets('AI-off card says credits were not charged', (t) async {
      await t.pumpWidget(_host(const AiOffCard()));
      expect(find.text('AI is switched off'), findsOneWidget);
      expect(find.textContaining('not charged'), findsOneWidget);
    });

    testWidgets('insufficient-credits card uses the server message or its two numbers', (t) async {
      await t.pumpWidget(_host(const AiInsufficientCard(info: AiInsufficient(required: 10, balance: 0))));
      expect(find.text('This generation costs 10 credits and you have 0.'), findsOneWidget);
      // The server's sentence says "buy credits or upgrade": not shown while digital purchases are off.
      await t.pumpWidget(_host(const AiInsufficientCard(info: AiInsufficient(required: 10, balance: 0, message: 'Buy more credits or upgrade your plan.'))));
      expect(find.text('This generation costs 10 credits and you have 0.'), findsOneWidget);
      expect(find.textContaining('Buy'), findsNothing);
      expect(find.textContaining('upgrade'), findsNothing);
    });

    testWidgets('error card has a 44 px Retry that calls back', (t) async {
      var retried = 0;
      await t.pumpWidget(_host(AiErrorCard(message: 'The AI provider is busy.', onRetry: () => retried++)));
      expect(find.text('The AI provider is busy.'), findsOneWidget);
      expect(t.getSize(find.byKey(const Key('aiRetry'))).height, greaterThanOrEqualTo(44));
      await t.tap(find.byKey(const Key('aiRetry')));
      expect(retried, 1);
    });

    testWidgets('skeleton and empty cards render', (t) async {
      await t.pumpWidget(_host(const Column(children: [AiGeneratingCard(label: 'Writing your listing…'), AiEmptyResult(text: 'Nothing yet')])));
      expect(find.byKey(const Key('aiSkeleton')), findsOneWidget);
      expect(find.text('Writing your listing…'), findsOneWidget);
      expect(find.byKey(const Key('aiEmpty')), findsOneWidget);
    });
  });

  group('AiToolPage states', () {
    late _FakeTool ctl;
    var generated = 0;

    Widget page({Widget? Function()? result}) => GetMaterialApp(
          home: AiToolPage(
            meta: AiToolMeta.emailCampaigns,
            state: ctl,
            onGenerate: () => generated++,
            skeletonLabel: 'Drafting…',
            emptyText: 'Your email will appear here.',
            form: const [Text('FORM')],
            resultBuilder: result ?? () => null,
          ),
        );

    setUp(() {
      Get.reset();
      ctl = _FakeTool();
      generated = 0;
    });

    testWidgets('empty first state, then generating shows the skeleton', (t) async {
      await t.pumpWidget(page());
      expect(find.text('FORM'), findsOneWidget);
      expect(find.byKey(const Key('aiEmpty')), findsOneWidget);
      ctl.isGenerating.value = true;
      await t.pump();
      expect(find.byKey(const Key('aiSkeleton')), findsOneWidget);
      expect(find.byKey(const Key('aiEmpty')), findsNothing);
    });

    testWidgets('error card with Retry runs the generate again', (t) async {
      await t.pumpWidget(page());
      ctl.generateError.value = 'Overloaded';
      await t.pump();
      expect(find.byKey(const Key('aiError')), findsOneWidget);
      await t.tap(find.byKey(const Key('aiRetry')));
      expect(generated, 1);
    });

    testWidgets('insufficient credits and AI off cards show, the form stays', (t) async {
      await t.pumpWidget(page());
      ctl.insufficient.value = const AiInsufficient(required: 5, balance: 0);
      ctl.aiOff.value = true;
      await t.pump();
      expect(find.byKey(const Key('aiInsufficient')), findsOneWidget);
      expect(find.byKey(const Key('aiOff')), findsOneWidget);
      expect(find.text('FORM'), findsOneWidget);
    });

    testWidgets('plan-locked replaces the form with the locked card', (t) async {
      await t.pumpWidget(page());
      ctl.planLockedMessage.value = 'Email campaigns is not included in your current platform plan.';
      await t.pump();
      expect(find.byKey(const Key('aiLocked')), findsOneWidget);
      expect(find.text("This feature isn't included in your current plan."), findsOneWidget);
      expect(find.text('FORM'), findsNothing);
      expect(find.byKey(const Key('aiGenerate')), findsNothing);
    });

    testWidgets('a result shows Regenerate and Use; no credit badge without a hub', (t) async {
      await t.pumpWidget(page(
        result: () => AiResultSection(
          toolType: 'email_campaigns',
          output: const {'subject': 'Hello', 'previewText': 'p', 'body': 'Body text'},
          creditsCharged: 5,
          isGenerating: false,
          accepted: false,
          isAccepting: false,
          onRegenerate: () {},
          onUse: () {},
        ),
      ));
      expect(find.text('Hello'), findsOneWidget);
      expect(find.text('Used 5 credits'), findsOneWidget);
      expect(find.byKey(const Key('aiRegenerate')), findsOneWidget);
      expect(find.byKey(const Key('aiUse')), findsOneWidget);
      expect(find.byType(AiCreditBadge), findsNothing);
    });
  });

  group('GenerationOutputView', () {
    final outputs = <String, Map<String, dynamic>>{
      'listing_writer': {'title': 'Maths Workbook', 'description': 'A long description of the workbook.', 'suggestedTags': ['maths', 'class 5']},
      'seo_booster': {
        'optimizedTitle': 'Class 9 Physics Notes',
        'optimizedTags': [
          {'tag': 'physics pdf', 'isVerifiedData': false},
          {'tag': 'matric notes', 'isVerifiedData': true},
        ],
        'rankingNotes': 'Keep the title short.',
        'lowConfidence': true,
      },
      'email_campaigns': {'subject': 'New notes', 'previewText': 'Preview', 'body': 'Body'},
      'worksheet_builder': {
        'title': 'Fractions',
        'sections': [
          {
            'instructions': 'Pick one.',
            'questions': [
              {'prompt': 'Add 3/8 + 2/8', 'choices': ['5/8', '1/2'], 'answer': '5/8'},
            ],
          },
        ],
      },
      'price_optimizer': {
        'suggestedPrice': 4500,
        'suggestedPriceMin': 4000,
        'suggestedPriceMax': 4900,
        'comparableListingsSampleSize': 1,
        'explanation': 'Similar listings sell in this range.',
        'currency': 'PKR',
      },
      'image_enhancer': {'originalImageUrl': null, 'enhancedImageUrl': null, 'note': 'Enhanced.'},
    };

    for (final (width, scale) in [for (final w in [390.0, 360.0]) for (final sc in [1.0, 1.3]) (w, sc)]) {
      for (final e in outputs.entries) {
        testWidgets('${e.key} renders without overflow (${width.toInt()} px, scale $scale)', (t) async {
          await t.pumpWidget(_host(GenerationOutputView(toolType: e.key, output: e.value), scale: scale, width: width));
          expect(t.takeException(), isNull);
          expect(find.byType(GenerationOutputView), findsOneWidget);
        });
      }
    }

    testWidgets('price shows the server figures as sent, advisory text and sample size', (t) async {
      await t.pumpWidget(_host(GenerationOutputView(toolType: 'price_optimizer', output: outputs['price_optimizer']!)));
      expect(find.text('Rs 4,500'), findsOneWidget);
      expect(find.text('Range: Rs 4,000 – Rs 4,900'), findsOneWidget);
      expect(find.text('Based on 1 comparable listing on this marketplace'), findsOneWidget);
    });

    testWidgets('price without a suggestion (no comparables) hides the price block', (t) async {
      await t.pumpWidget(_host(const GenerationOutputView(toolType: 'price_optimizer', output: {
        'suggestedPrice': null,
        'comparableListingsSampleSize': 0,
        'lowConfidence': true,
        'explanation': 'No comparable listings yet.',
      })));
      expect(find.byKey(const Key('aiSuggestedPrice')), findsNothing);
      expect(find.text('No comparable listings yet.'), findsOneWidget);
    });

    testWidgets('each text card has a Copy target of at least 44 px; empty fields are hidden', (t) async {
      await t.pumpWidget(_host(const GenerationOutputView(toolType: 'email_campaigns', output: {'subject': 'Hello', 'previewText': '', 'body': 'Body'})));
      expect(find.byKey(const Key('copy_Subject')), findsOneWidget);
      expect(find.byKey(const Key('copy_Body')), findsOneWidget);
      expect(find.text('PREVIEW TEXT'), findsNothing);
      final size = t.getSize(find.byKey(const Key('copy_Subject')));
      expect(size.height, greaterThanOrEqualTo(44));
      expect(size.width, greaterThanOrEqualTo(44));
    });

    testWidgets('SEO flags unverified tags and low confidence', (t) async {
      await t.pumpWidget(_host(GenerationOutputView(toolType: 'seo_booster', output: outputs['seo_booster']!)));
      expect(find.textContaining('No keyword research data'), findsOneWidget);
      expect(find.text('AI estimate, not verified search-volume data'), findsOneWidget);
    });

    testWidgets('sample output from a server without an AI provider is labelled', (t) async {
      await t.pumpWidget(_host(const GenerationOutputView(toolType: 'email_campaigns', output: {'subject': 'S', 'previewText': 'P', 'body': 'B', 'isSample': true, 'sampleNotice': 'Sample output - AI is not configured on this server.'})));
      expect(find.byKey(const Key('aiSampleNote')), findsOneWidget);
      expect(find.text('Sample output - AI is not configured on this server.'), findsOneWidget);
    });
  });

  group('history row and tool tile', () {
    for (final scale in [1.0, 1.3]) {
      testWidgets('row shows subject, status and cost without overflow (scale $scale)', (t) async {
        var tapped = 0;
        await t.pumpWidget(_host(
          Column(children: [
            AiGenerationRow(generation: _gen('listing_writer', 'succeeded', input: {'productType': 'Oxford Primary Maths Workbook for Class 5'}, credits: 5, at: DateTime.now()), onTap: () => tapped++),
            const SizedBox(height: 8),
            AiGenerationRow(generation: _gen('worksheet_builder', 'failed', at: DateTime.now()), onTap: () {}),
            const SizedBox(height: 8),
            AiGenerationRow(generation: _gen('image_enhancer', 'processing', at: DateTime.now()), onTap: () {}),
          ]),
          scale: scale,
        ));
        expect(find.text('Done'), findsOneWidget);
        expect(find.text('Failed'), findsOneWidget);
        expect(find.text('Running'), findsOneWidget);
        expect(find.textContaining('5 credits'), findsOneWidget);
        expect(find.textContaining('Not charged'), findsOneWidget);
        await t.tap(find.textContaining('Oxford Primary'));
        expect(tapped, 1);
        expect(t.takeException(), isNull);
      });

      testWidgets('tool tile shows the server cost and fits two columns (scale $scale)', (t) async {
        await t.pumpWidget(_host(
          IntrinsicHeight(
            child: Row(children: [
              Expanded(child: AiToolGridCard(meta: AiToolMeta.worksheetBuilder, costCredits: 10, onTap: () {})),
              const SizedBox(width: 12),
              Expanded(child: AiToolGridCard(meta: AiToolMeta.imageEnhancer, onTap: () {})),
            ]),
          ),
          scale: scale,
        ));
        expect(find.text('10 credits'), findsOneWidget);
        expect(find.byIcon(Icons.bolt_rounded), findsOneWidget); // no badge when the server sent no cost
        expect(t.takeException(), isNull);
      });
    }
  });
}
