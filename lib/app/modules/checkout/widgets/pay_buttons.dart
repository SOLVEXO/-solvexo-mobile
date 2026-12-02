import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// The checkout's payment buttons. One or two share a row; three or more
/// stack full width, so no label is ever cut ("Cash on Deli...") at any text
/// size or in Urdu. No buttons at all -> the "no payment method" note.
class PayButtons extends StatelessWidget {
  const PayButtons({super.key, required this.buttons});
  final List<Widget> buttons;

  /// Height the bottom bar needs (vertical padding included).
  static bool stacks(int count, double textScale, double width) => count >= 3 || (count == 2 && (textScale > 1.1 || width < 340));

  static double heightFor(int count, {double textScale = 1.0, double width = 400}) => 12 + 12 + (!stacks(count, textScale, width) ? 54 : count * 54 + (count - 1) * 8);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (buttons.isEmpty) {
      return Text(
        'No payment method is available for this order right now.'.tr,
        key: const Key('noPaymentMethod'),
        textAlign: TextAlign.center,
        style: TextStyle(color: cs.onSurfaceVariant),
      );
    }
    final mq = MediaQuery.of(context);
    if (!stacks(buttons.length, mq.textScaler.scale(1), mq.size.width)) {
      return Row(children: [
        for (var i = 0; i < buttons.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: buttons[i]),
        ],
      ]);
    }
    return Column(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < buttons.length; i++) ...[
        if (i > 0) const SizedBox(height: 8),
        SizedBox(width: double.infinity, child: buttons[i]),
      ],
    ]);
  }
}
