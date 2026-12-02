import 'package:book_store_app/app/modules/seller_orders/controllers/seller_orders_controller.dart';

/// Courier / tracking of a package (from the seller-order detail call).
class OrderTrackingInfo {
  final String? carrier;
  final String? trackingNumber;
  final String? trackingUrl;
  final DateTime? expectedDelivery;
  final String? note;

  const OrderTrackingInfo({this.carrier, this.trackingNumber, this.trackingUrl, this.expectedDelivery, this.note});

  static OrderTrackingInfo? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    String? s(dynamic v) {
      if (v == null || v is Map || v is List) return null;
      final t = '$v'.trim();
      return t.isEmpty ? null : t;
    }

    final t = OrderTrackingInfo(
      carrier: s(raw['carrier'] ?? raw['courier']),
      trackingNumber: s(raw['trackingNumber']),
      trackingUrl: s(raw['trackingUrl']),
      expectedDelivery: raw['expectedDeliveryDate'] == null ? null : DateTime.tryParse('${raw['expectedDeliveryDate']}')?.toLocal(),
      note: s(raw['note']),
    );
    return t.isEmpty ? null : t;
  }

  bool get isEmpty => carrier == null && trackingNumber == null && trackingUrl == null && expectedDelivery == null && note == null;

  /// The tracking link only when it is a plain http(s) URL.
  Uri? get safeLink => safeHttpUri(trackingUrl);
}

/// Parses [raw] and returns it only for http / https with a host (never
/// javascript:, file:, intent: ...).
Uri? safeHttpUri(String? raw) {
  if (raw == null) return null;
  final u = Uri.tryParse(raw.trim());
  if (u == null || !u.hasAuthority || u.host.isEmpty) return null;
  final scheme = u.scheme.toLowerCase();
  return scheme == 'http' || scheme == 'https' ? u : null;
}

/// One step of the package timeline.
class TimelineStep {
  final String label;
  final DateTime? at;
  final bool done;
  final bool current;
  final bool bad;
  final String? note;
  const TimelineStep(this.label, {this.at, this.done = false, this.current = false, this.bad = false, this.note});
}

/// The package's steps from its status and the dates the server sent. A step
/// with no date from the server shows no date.
List<TimelineStep> buildTimeline(SellerOrder o) {
  final created = o.createdAt;
  if (o.status == OrderStatus.cancelled) {
    return [
      TimelineStep('Order placed', at: created, done: true),
      TimelineStep('Cancelled', at: o.cancelledAt, done: true, current: true, bad: true, note: o.cancelReason),
    ];
  }
  if (o.status == OrderStatus.refunded) {
    return [
      TimelineStep('Order placed', at: created, done: true),
      const TimelineStep('Refunded', done: true, current: true, bad: true),
    ];
  }
  final rank = switch (o.status) {
    OrderStatus.pending => 0,
    OrderStatus.processing => 1,
    OrderStatus.shipped => 2,
    OrderStatus.delivered => 3,
    OrderStatus.completed => 4,
    _ => 0,
  };
  final names = ['Order placed', 'Processing', 'Shipped', 'Delivered', 'Completed'];
  final dates = <int, DateTime?>{0: created, 2: o.shippedAt, 3: o.deliveredAt};
  // Physical orders go through every step; a digital order has no shipping.
  final skip = o.isPhysical ? const <int>{} : const {1, 2, 3};
  return [
    for (var i = 0; i < names.length; i++)
      if (!skip.contains(i)) TimelineStep(names[i], at: dates[i], done: i <= rank, current: i == rank),
  ];
}

/// Confirm text for Mark as Paid: package, amount and order number as the server sent them.
String markPaidMessage({required String amountText, required String orderNumber}) =>
    'Mark $amountText as received for this package of order #$orderNumber?';
