import 'package:book_store_app/app/data/models/analytics/analytics_overview_model.dart';
import 'package:book_store_app/app/modules/seller/widgets/seller_sheet.dart';
import 'package:book_store_app/app/modules/seller_analytics/widgets/analytics_kpi_grid.dart';
import 'package:book_store_app/app/modules/seller_store_profile/widgets/store_info_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget c, double scale, {Size size = const Size(390, 844)}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(size: size, textScaler: TextScaler.linear(scale), padding: const EdgeInsets.only(top: 47)),
        child: Scaffold(body: c),
      ),
    );

void main() {
  for (final scale in [1.0, 1.3]) {
    testWidgets('SellerSheetFrame never grows taller than the screen below the status bar (scale $scale)', (t) async {
      await t.pumpWidget(_host(
        SellerSheetFrame(title: 'Tall sheet', children: [for (var i = 0; i < 40; i++) SizedBox(height: 60, child: Text('row $i'))]),
        scale,
      ));
      final h = t.getSize(find.byType(SellerSheetFrame)).height;
      expect(h, lessThanOrEqualTo(844 - 47));
      expect(t.takeException(), isNull);
    });

    testWidgets('analytics KPI cards show the server text and do not overflow (scale $scale)', (t) async {
      await t.pumpWidget(_host(SingleChildScrollView(child: AnalyticsKpiGrid(data: AnalyticsOverviewModel.empty)), scale));
      expect(find.text('Booked value'), findsOneWidget);
      expect(find.text('Total Orders'), findsOneWidget);
      expect(t.takeException(), isNull);
    });

    testWidgets('store info row keeps long values inside the card (scale $scale)', (t) async {
      await t.pumpWidget(_host(
        const StoreInfoRow(icon: Icons.mail_outline_rounded, label: 'Email', value: 'a.very.long.address.for.a.seller@some-long-domain-name.example.com'),
        scale,
      ));
      expect(t.takeException(), isNull);
    });
  }
}
