import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/app/components/custom_text.dart';
import 'package:book_store_app/app/data/services/currency_controller.dart';
import 'package:book_store_app/core/theme/base_spacing.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Flag + code shown for each currency [CurrencyController] supports.
/// UI-only display metadata — kept next to the widget rather than on the
/// controller, which only deals in currency codes.
const Map<String, _CurrencyDisplay> _currencyDisplay = {
  'PKR': _CurrencyDisplay(flag: '🇵🇰', name: 'Pakistani Rupee'),
  'USD': _CurrencyDisplay(flag: '🇺🇸', name: 'US Dollar'),
};

class _CurrencyDisplay {
  final String flag;
  final String name;
  const _CurrencyDisplay({required this.flag, required this.name});
}

/// Quick currency switcher — same 40px-tall footprint as the notification/
/// message [IconBadge]s it sits next to, so it lines up in the Home header
/// row. Changing it updates every converted price shown via
/// [CurrencyController] (currently: the Home products grid) and, for
/// logged-in buyers, persists the choice server-side.
class CurrencySelector extends StatelessWidget {
  /// [compact]: flag + arrow only (44 px tall), for tight headers.
  const CurrencySelector({super.key, this.compact = false});
  final bool compact;

  CurrencyController get _controller {
    if (!Get.isRegistered<CurrencyController>()) {
      Get.put(CurrencyController(), permanent: true);
    }
    return Get.find<CurrencyController>();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return Obx(() {
      final selected = controller.selectedCurrency.value;
      final selectedFlag = _currencyDisplay[selected]?.flag ?? '';

      return PopupMenuButton<String>(
        initialValue: selected,
        onSelected: controller.setCurrency,
        offset: const Offset(0, 50),
        elevation: 6,
        color: Get.theme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BaseRadius.md),
          side: BorderSide(color: Get.theme.colorScheme.outlineVariant),
        ),
        itemBuilder: (context) => CurrencyController.supportedCurrencies
            .map((currency) => _buildMenuItem(currency, selected))
            .toList(),
        child: Builder(builder: (context) {
          final cs = Theme.of(context).colorScheme;
          return Container(
            height: 44,
            constraints: const BoxConstraints(minWidth: 44),
            padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 12),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: cs.outlineVariant),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(selectedFlag, style: const TextStyle(fontSize: 17)),
                if (!compact) ...[
                  const SizedBox(width: 4),
                  Text(selected, style: TextStyle(color: cs.onSurface, fontSize: 13, fontWeight: FontWeight.w600)),
                ],
                Icon(Icons.keyboard_arrow_down_rounded, color: cs.onSurfaceVariant, size: 18),
              ],
            ),
          );
        }),
      );
    });
  }

  PopupMenuItem<String> _buildMenuItem(String currency, String selected) {
    final display = _currencyDisplay[currency];
    final isSelected = currency == selected;

    return PopupMenuItem<String>(
      value: currency,
      height: 48,
      child: Row(
        children: [
          CustomText(text: display?.flag ?? '', fontSize: 20),
          SizedBox(width: BaseSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomText(
                  text: currency,
                  color: isSelected ? Luxe.goldDeep : Get.theme.colorScheme.onSurface,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                if (display != null)
                  CustomText(
                    text: display.name,
                    color: Get.theme.colorScheme.onSurfaceVariant,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
              ],
            ),
          ),
          if (isSelected)
            Icon(
              Icons.check_circle_rounded,
              color: Luxe.goldDeep,
              size: 18,
            ),
        ],
      ),
    );
  }
}
