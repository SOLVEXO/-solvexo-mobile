import 'package:book_store_app/app/data/models/finance/earnings_models.dart';
import 'package:book_store_app/app/modules/seller_finance/controllers/seller_finance_controller.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/utils/money.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

// Finance page sections (docs Part B 6.10; checklist #6). Seller panel:
// English only. Every amount is shown exactly as the server sent it; nothing
// is computed, converted or animated on the device.

/// Titled card for one Finance section.
class FinanceSection extends StatelessWidget {
  const FinanceSection({super.key, required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SellerFormSection(title: title, child: child),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton({this.lines = 3, this.height = 18});
  final int lines;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme.surfaceContainerHighest;
    return Column(children: [
      for (var i = 0; i < lines; i++)
        Container(
          height: height,
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(12)),
        ),
    ]);
  }
}

class _ErrorRetry extends StatelessWidget {
  const _ErrorRetry({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(children: [
      Expanded(child: Text(message, style: TextStyle(fontSize: 13, color: cs.error))),
      LuxeButton(label: 'Retry', style: LuxeButtonStyle.ghost, expand: false, height: 44, onPressed: onRetry),
    ]);
  }
}

// ── Hero tiles ───────────────────────────────────────────────────────────────

class FinanceEarningsTiles extends StatelessWidget {
  const FinanceEarningsTiles({super.key, required this.controller});
  final SellerFinanceController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.summaryLoading.value && controller.summary.value == null) {
        return const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: _Skeleton(lines: 2, height: 96));
      }
      final s = controller.summary.value;
      if (s == null) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _ErrorRetry(message: 'Could not load your earnings.', onRetry: controller.loadSummary),
        );
      }
      String m(double v) => Money.format(v, s.currency);
      final release = s.clearingReleaseAt;
      final tiles = <Widget>[
        SellerStatCard(
          key: const Key('tileAvailable'),
          label: 'Available',
          valueText: m(s.available),
          delta: 'Ready for payout',
          icon: Icons.account_balance_wallet_outlined,
        ),
        SellerStatCard(
          key: const Key('tileClearing'),
          label: 'Clearing',
          valueText: m(s.clearing),
          delta: release == null ? (s.clearing > 0 ? null : 'Nothing clearing') : 'Earliest release ${DateFormat('d MMM').format(release)}',
          icon: Icons.hourglass_bottom_rounded,
        ),
        SellerStatCard(
          key: const Key('tileExpected'),
          label: 'Open-order estimate',
          valueText: m(s.expected.amount),
          delta: s.expected.openOrders == 0
              ? 'No open orders'
              : '${s.expected.openOrders} open · ${s.expected.toShip} to ship'
                  '${s.expected.feeEstimate > 0 ? ' · fee ≈ ${m(s.expected.feeEstimate)}' : ''}',
          icon: Icons.receipt_long_outlined,
        ),
        SellerStatCard(
          key: const Key('tileOwed'),
          label: 'Commission owed',
          valueText: m(s.commissionOwed),
          delta: s.commissionOwed > 0 ? 'Platform fee on cash you collected; taken from later sales' : 'Nothing owed',
          icon: Icons.percent_rounded,
        ),
      ];
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (s.isFlaggedForReview)
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: SellerNoteCard(
                  tone: LuxeTone.bad,
                  icon: Icons.error_outline_rounded,
                  text: 'Your wallet is under review by Edudeen. Payouts are paused until the review ends.',
                ),
              ),
            for (var i = 0; i < tiles.length; i += 2)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Expanded(child: tiles[i]),
                    const SizedBox(width: 10),
                    Expanded(child: tiles[i + 1]),
                  ]),
                ),
              ),
          ],
        ),
      );
    });
  }
}

// ── Monthly statement ────────────────────────────────────────────────────────

class FinanceStatementCard extends StatelessWidget {
  const FinanceStatementCard({super.key, required this.controller});
  final SellerFinanceController controller;

  @override
  Widget build(BuildContext context) {
    return FinanceSection(
      title: 'Monthly statement',
      child: Obx(() {
        final cs = Theme.of(context).colorScheme;
        final header = Row(children: [
          _NavButton(label: 'Previous month', icon: Icons.chevron_left_rounded, onTap: controller.previousMonth),
          Expanded(
            child: Text(controller.statementMonthLabel,
                key: const Key('statementMonth'), textAlign: TextAlign.center, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: cs.onSurface)),
          ),
          _NavButton(label: 'Next month', icon: Icons.chevron_right_rounded, onTap: controller.canGoNextMonth ? controller.nextMonth : null),
        ]);
        Widget body;
        final st = controller.statement.value;
        if (controller.statementLoading.value) {
          body = const _Skeleton(lines: 4);
        } else if (controller.statementFailed.value || st == null) {
          body = _ErrorRetry(message: 'Could not load the statement.', onRetry: controller.loadStatement);
        } else if (st.orderCount == 0 && st.rows.isEmpty) {
          body = Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text('No sales in ${controller.statementMonthLabel}.', textAlign: TextAlign.center, style: TextStyle(color: cs.onSurfaceVariant)),
          );
        } else {
          String m(double v) => Money.format(v, st.currency);
          body = Column(children: [
            _Row('Orders', '${st.orderCount}'),
            _Row('Gross sales', m(st.gross)),
            _Row('Platform fee', m(st.platformFee)),
            _Row('Payment processing', m(st.processingFee)),
            _Row('Refunds', m(st.refunds)),
            Divider(color: cs.outlineVariant),
            _Row('Net', m(st.net), bold: true),
            if (st.truncated)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('Long month: download the file for every line.', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
              ),
          ]);
        }
        final busy = controller.downloading.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            body,
            const SizedBox(height: 12),
            Row(children: [
              for (final f in const ['csv', 'pdf']) ...[
                Expanded(
                  child: LuxeButton(
                    key: Key('download_$f'),
                    label: f.toUpperCase(),
                    icon: Icons.download_rounded,
                    style: LuxeButtonStyle.ghost,
                    height: 48,
                    loading: busy == f,
                    onPressed: busy != null || st == null ? null : () => controller.downloadStatement(f),
                  ),
                ),
                if (f == 'csv') const SizedBox(width: 8),
              ],
            ]),
          ],
        );
      }),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.label, required this.icon, required this.onTap});
  final String label;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(width: 48, height: 48, child: Icon(icon, color: onTap == null ? cs.outline : cs.onSurface)),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.bold = false});
  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final style = TextStyle(fontSize: bold ? 16 : 14, fontWeight: bold ? FontWeight.w700 : FontWeight.w400, color: cs.onSurface);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Expanded(child: Text(label, style: style)),
        const SizedBox(width: 8),
        Flexible(child: Text(value, textAlign: TextAlign.end, style: style)),
      ]),
    );
  }
}

// ── Fee estimate + how fees work ─────────────────────────────────────────────

class FinanceFeeEstimateCard extends StatefulWidget {
  const FinanceFeeEstimateCard({super.key, required this.controller});
  final SellerFinanceController controller;

  @override
  State<FinanceFeeEstimateCard> createState() => _FinanceFeeEstimateCardState();
}

class _FinanceFeeEstimateCardState extends State<FinanceFeeEstimateCard> {
  final _price = TextEditingController();

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return FinanceSection(
      title: 'Fee estimate',
      child: Obx(() {
        final cs = Theme.of(context).colorScheme;
        final s = c.summary.value;
        final currency = s?.currency ?? '';
        final est = c.feeEstimate.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LuxeSegmented(
              items: const ['Digital', 'Physical'],
              index: c.feeType.value == 'physical' ? 1 : 0,
              onChanged: (i) {
                c.feeType.value = i == 1 ? 'physical' : 'digital';
                c.feeEstimate.value = null;
              },
            ),
            const SizedBox(height: 12),
            LuxeField(
              key: const Key('feePrice'),
              label: currency.isEmpty ? 'Item price' : 'Item price (${Money.symbol(currency)})',
              controller: _price,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.done,
              onSubmitted: c.estimateFee,
              errorText: c.feeError.value,
            ),
            const SizedBox(height: 12),
            LuxeButton(
              key: const Key('feeEstimateButton'),
              label: 'Estimate my earnings',
              height: 48,
              loading: c.feeLoading.value,
              onPressed: c.feeLoading.value ? null : () => c.estimateFee(_price.text),
            ),
            if (est != null) ...[
              const SizedBox(height: 12),
              _Row('Platform fee', Money.format(est.fee, est.currency)),
              _Row('You receive', Money.format(est.net, est.currency), bold: true),
              if (est.reason != null && est.reason!.isNotEmpty) Text(est.reason!, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            ],
            if (s != null) _HowFeesWork(summary: s),
          ],
        );
      }),
    );
  }
}

class _HowFeesWork extends StatelessWidget {
  const _HowFeesWork({required this.summary});
  final EarningsSummary summary;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final lines = <String>[
      for (final e in summary.platformFees.entries)
        '${e.key[0].toUpperCase()}${e.key.substring(1)} items: platform fee ${e.value.label}. Never on shipping.',
      if (summary.cardProcessingPercent != null)
        'Card payments: ${summary.cardProcessingPercent}% + ${Money.usd(summary.cardProcessingFixedUSD)} processing. Not charged on COD or bank transfer.',
      if (summary.clearingDaysCard != null || summary.clearingDaysOther != null)
        'Money clears after ${summary.clearingDaysCard ?? '-'} days for card sales and ${summary.clearingDaysOther ?? '-'} days for other payments, then becomes available.',
      'Cash you collect yourself (COD): the platform fee is recorded as "Commission owed" and taken from later sales.',
    ];
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        minTileHeight: 48,
        title: Text('How fees work', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: cs.onSurface)),
        children: [
          for (final l in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('•  '),
                Expanded(child: Text(l, style: TextStyle(fontSize: 12, height: 1.4, color: cs.onSurfaceVariant))),
              ]),
            ),
        ],
      ),
    );
  }
}

// ── Payout history ───────────────────────────────────────────────────────────

class FinancePayoutHistory extends StatelessWidget {
  const FinancePayoutHistory({super.key, required this.controller});
  final SellerFinanceController controller;

  @override
  Widget build(BuildContext context) {
    return FinanceSection(
      title: 'Payout history',
      child: Obx(() {
        final cs = Theme.of(context).colorScheme;
        if (controller.payoutsLoading.value && controller.payouts.isEmpty) return const _Skeleton(lines: 3);
        if (controller.payoutsFailed.value) {
          return _ErrorRetry(message: 'Could not load payouts.', onRetry: controller.loadPayouts);
        }
        if (controller.payouts.isEmpty) {
          return Text('No payouts yet. Request one when you have an available balance.', style: TextStyle(color: cs.onSurfaceVariant));
        }
        return Column(children: [
          for (final p in controller.payouts)
            ListTile(
              contentPadding: EdgeInsets.zero,
              minTileHeight: 56,
              title: Text(Money.format(p.amount, p.currency), style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('${DateFormat('d MMM yyyy').format(p.createdAt.toLocal())}${p.failureReason != null ? ' · ${p.failureReason}' : ''}'),
              trailing: LuxeBadge(p.status[0].toUpperCase() + p.status.substring(1), tone: switch (p.status) {
                'paid' || 'completed' => LuxeTone.ok,
                'failed' || 'rejected' => LuxeTone.bad,
                _ => LuxeTone.warn,
              }),
            ),
        ]);
      }),
    );
  }
}
