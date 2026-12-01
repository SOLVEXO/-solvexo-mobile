import 'package:book_store_app/app/modules/seller/widgets/screen_states.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child, {double scale = 1.0, double width = 390}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(size: Size(width, 844), textScaler: TextScaler.linear(scale)),
        child: Scaffold(body: SingleChildScrollView(child: SizedBox(width: width, child: child))),
      ),
    );

void main() {
  for (final (width, scale) in [for (final w in [390.0, 360.0]) for (final sc in [1.0, 1.3]) (w, sc)]) {
    group('width ${width.toInt()} scale $scale', () {
      testWidgets('SellerStatCard counts up to the count and shows delta', (t) async {
        await t.pumpWidget(_host(const SellerStatCard(label: 'Orders to ship', count: 12, delta: '+8% vs last week', deltaUp: true), scale: scale, width: width));
        await t.pump(const Duration(milliseconds: 800));
        expect(find.text('12'), findsOneWidget);
        expect(find.text('+8% vs last week'), findsOneWidget);
        expect(t.takeException(), isNull);
      });

      testWidgets('SellerStatCard hides delta when null', (t) async {
        await t.pumpWidget(_host(const SellerStatCard(label: 'Products', valueText: '4/10'), scale: scale, width: width));
        expect(find.text('4/10'), findsOneWidget);
        expect(find.byIcon(Icons.trending_up_rounded), findsNothing);
      });

      testWidgets('SellerHeroMoneyCard ends exactly on the server value', (t) async {
        String fmt(num v) => 'Rs ${v.round()}';
        await t.pumpWidget(_host(SellerHeroMoneyCard(label: 'Revenue', value: 48250, format: fmt, delta: '+4% vs yesterday', deltaUp: true, footer: const [('Orders', '14'), ('Avg order', 'Rs 3,446')]), scale: scale, width: width));
        await t.pump(const Duration(milliseconds: 100));
        await t.pump(const Duration(milliseconds: 1000));
        expect(find.text('Rs 48250'), findsOneWidget);
        expect(find.text('Avg order'), findsOneWidget);
        expect(t.takeException(), isNull);
      });

      testWidgets('SellerHeroMoneyCard shows a dash when the server sent nothing', (t) async {
        await t.pumpWidget(_host(SellerHeroMoneyCard(label: 'Revenue', value: null, format: (v) => '$v'), scale: scale, width: width));
        expect(find.text('—'), findsOneWidget);
      });

      testWidgets('SellerOrderCard shows the real number, badges and actions', (t) async {
        var taps = 0;
        await t.pumpWidget(_host(
          SellerOrderCard(
            orderNumber: 'ED-1042',
            statusLabel: 'Processing',
            statusTone: LuxeTone.blue,
            title: 'A very long product name that should wrap onto a second line and then ellipsize nicely',
            meta: 'Ayesha Khan · Physical',
            amountText: 'Rs 1,980',
            date: '12 Nov 2026',
            badges: const [SellerUrgencyBadge('Overdue 1 d', urgency: SellerUrgency.overdue)],
            actions: LuxeButton(label: 'Mark shipped', onPressed: () => taps++),
          ),
          scale: scale,
          width: width,
        ));
        expect(find.text('#ED-1042'), findsOneWidget);
        expect(find.text('Overdue 1 d'), findsOneWidget);
        await t.tap(find.text('Mark shipped'));
        expect(taps, 1);
        expect(t.takeException(), isNull);
      });

      testWidgets('SellerProductRow hides price and stock chips when null', (t) async {
        await t.pumpWidget(_host(const SellerProductRow(title: 'Grade 5 Maths'), scale: scale, width: width));
        expect(find.byType(LuxeBadge), findsNothing);
        await t.pumpWidget(_host(const SellerProductRow(title: 'Grade 5 Maths', priceText: 'Rs 800', stockText: '3 left', lowStock: true), scale: scale, width: width));
        expect(find.text('Rs 800'), findsOneWidget);
        expect(find.text('3 left'), findsOneWidget);
        expect(t.takeException(), isNull);
      });

      testWidgets('SellerFilterChipRow shows counts and reports taps', (t) async {
        var picked = 'all';
        await t.pumpWidget(_host(
          SellerFilterChipRow<String>(values: const ['all', 'ship'], selected: 'all', labelOf: (v) => v == 'all' ? 'All' : 'To ship', countOf: (v) => v == 'all' ? 20 : 12, onSelected: (v) => picked = v),
          scale: scale,
          width: width,
        ));
        expect(find.text('All (20)'), findsOneWidget);
        await t.tap(find.text('To ship (12)'));
        expect(picked, 'ship');
      });

      testWidgets('SellerSaveBar disables while busy', (t) async {
        var saves = 0;
        await t.pumpWidget(_host(SellerSaveBar(label: 'Save', onPressed: () => saves++), scale: scale, width: width));
        await t.tap(find.text('Save'));
        expect(saves, 1);
        await t.pumpWidget(_host(SellerSaveBar(label: 'Save', busy: true, onPressed: () => saves++), scale: scale, width: width));
        await t.tap(find.text('Save'), warnIfMissed: false);
        expect(saves, 1);
      });

      testWidgets('SellerSectionRow, note and lock cards render without overflow', (t) async {
        await t.pumpWidget(_host(
          Column(children: [
            SellerSectionRow(icon: Icons.storefront_outlined, title: 'Store settings', subtitle: 'Name, banner, delivery', trailingText: '3', locked: true, onTap: () {}),
            const SellerNoteCard(title: 'Heads up', text: 'Customer phone numbers are masked until you ship.'),
            const SellerLockCard(title: 'Available on Pro', text: 'Upgrade your plan to see this.'),
          ]),
          scale: scale,
          width: width,
        ));
        expect(find.text('Available on Pro'), findsOneWidget);
        expect(t.takeException(), isNull);
      });

      testWidgets('SellerAreaChartCard is hidden under two points', (t) async {
        await t.pumpWidget(_host(const SellerAreaChartCard(title: 'Revenue', values: [5]), scale: scale, width: width));
        expect(find.text('Revenue'), findsNothing);
        await t.pumpWidget(_host(const SellerAreaChartCard(title: 'Revenue', values: [1, 4, 2, 6], headline: 'Rs 13', startLabel: '1 Nov', endLabel: '4 Nov'), scale: scale, width: width));
        expect(find.text('Revenue'), findsOneWidget);
        expect(t.takeException(), isNull);
      });
    });
  }

  for (final (width, scale) in [for (final w in [390.0, 360.0]) for (final sc in [1.0, 1.3]) (w, sc)]) {
    testWidgets('seller states render at $width px, $scale: skeleton, error + Retry, empty', (t) async {
      var retries = 0;
      Widget h(Widget c) => MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(size: Size(width, 700), textScaler: TextScaler.linear(scale)),
              child: Scaffold(body: c),
            ),
          );
      await t.pumpWidget(h(const ListSkeleton()));
      expect(find.byKey(const Key('listSkeleton')), findsOneWidget);

      await t.pumpWidget(h(ErrorRetry(message: 'Could not load orders', onRetry: () => retries++)));
      expect(find.text('Could not load orders'), findsOneWidget);
      await t.tap(find.byKey(const Key('retry')));
      expect(retries, 1);

      await t.pumpWidget(h(const EmptyMessage(icon: Icons.receipt_long_outlined, title: 'No orders found', body: 'Orders will appear here once received')));
      expect(find.text('No orders found'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }

  for (final (width, scale) in [for (final w in [390.0, 360.0]) for (final sc in [1.0, 1.3]) (w, sc)]) {
    group('form widgets at $width px, $scale', () {
      testWidgets('SellerInput reports typing and shows the prefix', (t) async {
        String typed = '';
        await t.pumpWidget(_host(SellerInput(hintText: '0.00', prefixIcon: const Text('Rs'), onChanged: (v) => typed = v), scale: scale, width: width));
        await t.enterText(find.byType(TextFormField), '450');
        expect(typed, '450');
        expect(find.text('Rs'), findsOneWidget);
        expect(t.takeException(), isNull);
      });

      testWidgets('SellerFormSection, toggle, check row, add button and picker work', (t) async {
        var toggles = 0, checks = 0, adds = 0, picks = 0;
        await t.pumpWidget(_host(
          SellerFormSection(
            title: 'Basics',
            hint: 'A hint that is long enough to wrap onto a second line at the larger text size',
            child: Column(children: [
              SellerToggleTile(icon: Icons.store_rounded, title: 'List on EduDeen Marketplace', subtitle: 'Make visible to all marketplace buyers', value: false, onChanged: () => toggles++),
              SellerCheckRow(label: 'Unlimited downloads', value: true, onChanged: () => checks++),
              SellerAddButton(label: 'Add Variant', onTap: () => adds++),
              SellerPickerField(text: '', placeholder: 'None selected', onTap: () => picks++),
            ]),
          ),
          scale: scale,
          width: width,
        ));
        await t.tap(find.text('List on EduDeen Marketplace'));
        await t.tap(find.text('Unlimited downloads'));
        await t.tap(find.text('Add Variant'));
        await t.tap(find.text('None selected'));
        expect([toggles, checks, adds, picks], [1, 1, 1, 1]);
        expect(t.takeException(), isNull);
      });

      testWidgets('SellerSearchField shows clear only with text and calls back', (t) async {
        var cleared = 0;
        final c = TextEditingController(text: 'tas');
        await t.pumpWidget(_host(SellerSearchField(controller: c, hint: 'Search products', onChanged: (_) {}, showClear: true, onClear: () => cleared++), scale: scale, width: width));
        await t.tap(find.byIcon(Icons.close_rounded));
        expect(cleared, 1);
        await t.pumpWidget(_host(SellerSearchField(controller: c, hint: 'Search products', onChanged: (_) {}), scale: scale, width: width));
        expect(find.byIcon(Icons.close_rounded), findsNothing);
      });

      testWidgets('SellerProductRow price and stock chips are edit targets', (t) async {
        var price = 0, stock = 0;
        await t.pumpWidget(_host(
          SellerProductRow(title: 'Hifz Notebook', priceText: 'Rs 450', stockText: 'Stock 3', lowStock: true, onPriceTap: () => price++, onStockTap: () => stock++),
          scale: scale,
          width: width,
        ));
        await t.tap(find.text('Rs 450'));
        await t.tap(find.text('Stock 3'));
        expect([price, stock], [1, 1]);
        // 44 px minimum height for the tap target.
        expect(t.getSize(find.ancestor(of: find.text('Rs 450'), matching: find.byType(ConstrainedBox)).first).height, greaterThanOrEqualTo(44));
      });
    });
  }
}
