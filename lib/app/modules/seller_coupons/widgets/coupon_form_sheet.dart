import 'package:book_store_app/app/data/models/marketing/coupon_model.dart';
import 'package:book_store_app/app/modules/seller/utils/store_currency.dart';
import 'package:book_store_app/app/modules/seller/widgets/seller_sheet.dart';
import 'package:book_store_app/app/modules/seller_coupons/controllers/seller_coupons_controller.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Create/edit bottom sheet for a coupon — reused for both flows; when
/// [existing] is null this is "Create Coupon", otherwise "Edit Coupon".
class CouponFormSheet extends StatefulWidget {
  final SellerCouponsController controller;
  final CouponModel? existing;

  const CouponFormSheet({super.key, required this.controller, this.existing});

  static void show(BuildContext context, SellerCouponsController controller, {CouponModel? existing}) {
    showSellerSheet<void>(CouponFormSheet(controller: controller, existing: existing));
  }

  @override
  State<CouponFormSheet> createState() => _CouponFormSheetState();
}

class _CouponFormSheetState extends State<CouponFormSheet> {
  late final TextEditingController _codeCtrl;
  late final TextEditingController _valueCtrl;
  late final TextEditingController _minOrderCtrl;
  late final TextEditingController _usageLimitCtrl;
  String _discountType = 'percentage';
  DateTime? _expiresAt;

  /// Inline validation messages (same rules as before; shown under the field).
  String? _codeError;
  String? _valueError;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _codeCtrl = TextEditingController(text: e?.code ?? '');
    _valueCtrl = TextEditingController(text: e != null ? _trimZero(e.discountValue) : '');
    _minOrderCtrl = TextEditingController(text: e?.minOrderAmount != null ? _trimZero(e!.minOrderAmount!) : '');
    _usageLimitCtrl = TextEditingController(text: e?.usageLimit?.toString() ?? '');
    _discountType = e?.discountType ?? 'percentage';
    _expiresAt = e?.expiresAt;
  }

  String _trimZero(double v) => v.truncateToDouble() == v ? v.toStringAsFixed(0) : v.toString();

  @override
  void dispose() {
    _codeCtrl.dispose();
    _valueCtrl.dispose();
    _minOrderCtrl.dispose();
    _usageLimitCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickExpiry() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiresAt ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
    );
    if (picked != null) setState(() => _expiresAt = picked);
  }

  Future<void> _submit() async {
    final code = _codeCtrl.text.trim();
    final value = double.tryParse(_valueCtrl.text.trim());

    final codeError = code.isEmpty ? 'Enter a coupon code' : null;
    final valueError = (value == null || value <= 0)
        ? 'Enter a valid discount value'
        : (_discountType == 'percentage' && value > 100
            ? 'Percentage discount cannot exceed 100'
            : (_discountType == 'fixed' && (double.tryParse(_minOrderCtrl.text.trim()) ?? 0) > 0 && value > double.parse(_minOrderCtrl.text.trim())
                ? 'Fixed discount cannot be more than the minimum order amount'
                : null)); // the server enforces exactly these (marketing.service: 100 cap, fixed <= minimum order)
    setState(() {
      _codeError = codeError;
      _valueError = valueError;
    });
    if (codeError != null || valueError != null || value == null) return;

    final minOrder = double.tryParse(_minOrderCtrl.text.trim());
    final usageLimit = int.tryParse(_usageLimitCtrl.text.trim());
    final expiresAtStr = _expiresAt?.toIso8601String();

    bool ok;
    if (_isEdit) {
      ok = await widget.controller.updateCoupon(
        widget.existing!,
        code: code,
        discountType: _discountType,
        discountValue: value,
        minOrderAmount: minOrder,
        usageLimit: usageLimit,
        expiresAt: expiresAtStr,
      );
    } else {
      ok = await widget.controller.createCoupon(
        code: code,
        discountType: _discountType,
        discountValue: value,
        minOrderAmount: minOrder,
        usageLimit: usageLimit,
        expiresAt: expiresAtStr,
      );
    }

    if (ok && mounted) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 12);
    final cs = Theme.of(context).colorScheme;
    return SellerSheetFrame(
      title: _isEdit ? 'Edit Coupon' : 'Create Coupon',
      children: [
        LuxeField(label: 'Coupon Code (e.g. BACK2SCHOOL)', controller: _codeCtrl, errorText: _codeError, onChanged: (_) => setState(() => _codeError = null)),
        gap,
        LuxeSegmented(
          items: const ['Percentage', 'Fixed Amount'],
          index: _discountType == 'fixed' ? 1 : 0,
          onChanged: (i) => setState(() {
            _discountType = i == 1 ? 'fixed' : 'percentage';
            _valueError = null;
          }),
        ),
        gap,
        LuxeField(
          label: _discountType == 'percentage' ? 'Discount (%)' : 'Discount Amount (${StoreCurrency.symbol})',
          controller: _valueCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          errorText: _valueError,
          onChanged: (_) => setState(() => _valueError = null),
        ),
        gap,
        LuxeField(label: 'Minimum Order Amount (optional)', controller: _minOrderCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
        gap,
        LuxeField(label: 'Usage Limit (optional)', controller: _usageLimitCtrl, keyboardType: TextInputType.number),
        gap,
        Row(children: [
          Expanded(
            child: SellerPickerField(
              text: _expiresAt != null ? 'Expires ${DateFormat('MMM d, yyyy').format(_expiresAt!)}' : '',
              placeholder: 'No expiry (optional)',
              onTap: _pickExpiry,
            ),
          ),
          if (_expiresAt != null)
            Semantics(
              button: true,
              label: 'Clear expiry',
              child: GestureDetector(
                onTap: () => setState(() => _expiresAt = null),
                behavior: HitTestBehavior.opaque,
                child: SizedBox(width: 48, height: 48, child: Icon(Icons.close_rounded, size: 20, color: cs.onSurfaceVariant)),
              ),
            ),
        ]),
        const SizedBox(height: 18),
        Obx(() => LuxeButton(
              label: _isEdit ? 'Save Changes' : 'Create Coupon',
              height: 52,
              loading: widget.controller.isSaving.value,
              onPressed: widget.controller.isSaving.value ? null : _submit,
            )),
      ],
    );
  }
}

