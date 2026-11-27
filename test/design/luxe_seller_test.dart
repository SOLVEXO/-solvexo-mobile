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
  for (final scale in [1.0, 1.3]) {
    group('scale $scale', () {
      testWidgets('SellerStatCard counts up to the count and shows delta', (t) async {
        await t.pumpWidget(_host(const SellerStatCard(label: 'Orders to ship', count: 12, delta: '+8% vs last week', deltaUp: true), scale: scale));
        await t.pump(const Duration(milliseconds: 800));
        expect(find.text('12'), findsOneWidget);
        expect(find.text('+8% vs last week'), findsOneWidget);
        expect(t.takeException(), isNull);
      });

      testWidgets('SellerStatCard hides delta when null', (t) async {
        await t.pumpWidget(_host(const SellerStatCard(label: 'Products', valueText: '4/10'), scale: scale));
        expect(find.text('4/10'), findsOneWidget);
        expect(find.byIcon(Icons.trending_up_rounded), findsNothing);
      });

      testWidgets('SellerHeroMoneyCard ends exactly on the server value', (t) async {
        String fmt(num v) => 'Rs ${v.round()}';
        await t.pumpWidget(_host(SellerHeroMoneyCard(label: 'Revenue', value: 48250, format: fmt, delta: '+4% vs yesterday', deltaUp: true, footer: const [('Orders', '14'), ('Avg order', 'Rs 3,446')]), scale: scale));
        await t.pump(const Duration(milliseconds: 100));
        await t.pump(const Duration(milliseconds: 1000));
        expect(find.text('Rs 48250'), findsOneWidget);
        expect(find.text('Avg order'), findsOneWidget);
        expect(t.takeException(), isNull);
      });

      testWidgets('SellerHeroMoneyCard shows a dash when the server sent nothing', (t) async {
        await t.pumpWidget(_host(SellerHeroMoneyCard(label: 'Revenue', value: null, format: (v) => '$v'), scale: scale));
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
        ));
        expect(find.text('#ED-1042'), findsOneWidget);
        expect(find.text('Overdue 1 d'), findsOneWidget);
        await t.tap(find.text('Mark shipped'));
        expect(taps, 1);
        expect(t.takeException(), isNull);
      });

      testWidgets('SellerProductRow hides price and stock chips when null', (t) async {
        await t.pumpWidget(_host(const SellerProductRow(title: 'Grade 5 Maths'), scale: scale));
        expect(find.byType(LuxeBadge), findsNothing);
        await t.pumpWidget(_host(const SellerProductRow(title: 'Grade 5 Maths', priceText: 'Rs 800', stockText: '3 left', lowStock: true), scale: scale));
        expect(find.text('Rs 800'), findsOneWidget);
        expect(find.text('3 left'), findsOneWidget);
        expect(t.takeException(), isNull);
      });

      testWidgets('SellerFilterChipRow shows counts and reports taps', (t) async {
        var picked = 'all';
        await t.pumpWidget(_host(
          SellerFilterChipRow<String>(values: const ['all', 'ship'], selected: 'all', labelOf: (v) => v == 'all' ? 'All' : 'To ship', countOf: (v) => v == 'all' ? 20 : 12, onSelected: (v) => picked = v),
          scale: scale,
        ));
        expect(find.text('All (20)'), findsOneWidget);
        await t.tap(find.text('To ship (12)'));
        expect(picked, 'ship');
      });

      testWidgets('SellerSaveBar disables while busy', (t) async {
        var saves = 0;
        await t.pumpWidget(_host(SellerSaveBar(label: 'Save', onPressed: () => saves++), scale: scale));
        await t.tap(find.text('Save'));
        expect(saves, 1);
        await t.pumpWidget(_host(SellerSaveBar(label: 'Save', busy: true, onPressed: () => saves++), scale: scale));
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
        ));
        expect(find.text('Available on Pro'), findsOneWidget);
        expect(t.takeException(), isNull);
      });

      testWidgets('SellerAreaChartCard is hidden under two points', (t) async {
        await t.pumpWidget(_host(const SellerAreaChartCard(title: 'Revenue', values: [5]), scale: scale));
        expect(find.text('Revenue'), findsNothing);
        await t.pumpWidget(_host(const SellerAreaChartCard(title: 'Revenue', values: [1, 4, 2, 6], headline: 'Rs 13', startLabel: '1 Nov', endLabel: '4 Nov'), scale: scale));
        expect(find.text('Revenue'), findsOneWidget);
        expect(t.takeException(), isNull);
      });
    });
  }

  for (final scale in [1.0, 1.3]) {
    testWidgets('seller states render at $scale: skeleton, error + Retry, empty', (t) async {
      var retries = 0;
      Widget h(Widget c) => MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(size: const Size(390, 700), textScaler: TextScaler.linear(scale)),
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
}
