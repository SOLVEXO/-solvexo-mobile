import 'package:book_store_app/app/modules/seller_orders/controllers/seller_orders_controller.dart';
import 'package:book_store_app/app/modules/seller_orders/models/seller_order_extras.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/utils/toast_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

String _when(DateTime d) => DateFormat('d MMM y · h:mm a').format(d);

/// Copies [text] and says so. Used for the order number and tracking number.
void copyToClipboard(String label, String text) {
  Clipboard.setData(ClipboardData(text: text));
  ToastUtil.showToast('$label copied');
}

/// A row whose value can be copied (44 px target).
class CopyRow extends StatelessWidget {
  const CopyRow({super.key, required this.label, required this.value, required this.copyLabel});
  final String label;
  final String value;
  final String copyLabel;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: 'Copy $copyLabel $value',
      child: GestureDetector(
        key: Key('copy_$copyLabel'),
        behavior: HitTestBehavior.opaque,
        onTap: () => copyToClipboard(copyLabel, value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              SizedBox(width: 110, child: Text(label, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant))),
              Expanded(child: Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: cs.onSurface))),
              Icon(Icons.copy_rounded, size: 18, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

/// Where the package is: one line per step, dated when the server sent a date.
class OrderTimeline extends StatelessWidget {
  const OrderTimeline({super.key, required this.steps});
  final List<TimelineStep> steps;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 24,
                  child: Column(
                    children: [
                      Container(
                        width: 14,
                        height: 14,
                        margin: const EdgeInsets.only(top: 3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: steps[i].bad ? const Color(0xFFDE4560) : (steps[i].done ? Luxe.gold : Colors.transparent),
                          border: Border.all(color: steps[i].bad ? const Color(0xFFDE4560) : (steps[i].done ? Luxe.goldDeep : cs.outlineVariant), width: 2),
                        ),
                      ),
                      if (i < steps.length - 1) Expanded(child: Container(width: 2, color: steps[i + 1].done ? Luxe.gold : cs.outlineVariant)),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(steps[i].label, style: TextStyle(fontSize: 14, fontWeight: steps[i].current ? FontWeight.w700 : FontWeight.w500, color: steps[i].done ? cs.onSurface : cs.onSurfaceVariant)),
                        if (steps[i].at != null) Text(_when(steps[i].at!.toLocal()), style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                        if (steps[i].note != null) Padding(padding: const EdgeInsets.only(top: 2), child: Text(steps[i].note!, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant))),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Courier, tracking number (copyable) and a link that opens only for http(s).
class TrackingBlock extends StatelessWidget {
  const TrackingBlock({super.key, required this.tracking});
  final OrderTrackingInfo tracking;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final link = tracking.safeLink;
    Widget row(String l, String v) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 110, child: Text(l, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant))),
            Expanded(child: Text(v, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: cs.onSurface))),
          ]),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tracking.carrier != null) row('Courier', tracking.carrier!),
        if (tracking.trackingNumber != null) CopyRow(label: 'Tracking no.', value: tracking.trackingNumber!, copyLabel: 'Tracking number'),
        if (tracking.expectedDelivery != null) row('Expected', DateFormat('d MMM y').format(tracking.expectedDelivery!.toLocal())),
        if (tracking.note != null) row('Note', tracking.note!),
        if (link != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const Key('openTracking'),
              style: TextButton.styleFrom(minimumSize: const Size(44, 44), foregroundColor: Luxe.goldDeep),
              onPressed: () => launchUrl(link, mode: LaunchMode.externalApplication),
              icon: const Icon(Icons.open_in_new_rounded, size: 18),
              label: const Text('Track parcel'),
            ),
          ),
      ],
    );
  }
}

/// Card shell used by the new blocks (same look as the other detail cards).
class DetailCard extends StatelessWidget {
  const DetailCard({super.key, required this.icon, required this.title, required this.child});
  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return LuxeSurface(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Icon(icon, size: 18, color: Luxe.goldDeep),
            const SizedBox(width: 8),
            Expanded(child: Text(title, style: TextStyle(fontFamily: Luxe.serif, fontSize: 16, fontWeight: FontWeight.w600, color: cs.onSurface))),
          ]),
          const SizedBox(height: 12),
          Divider(height: 1, color: cs.outlineVariant),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

/// Convenience for the order's own timeline steps.
List<TimelineStep> stepsFor(SellerOrder o) => buildTimeline(o);
