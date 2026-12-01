import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/app/data/repositories/auth_repository.dart';
import 'package:book_store_app/utils/password_rules.dart';
import 'package:book_store_app/shared_prefrences/app_prefrences.dart';
import 'package:book_store_app/utils/toast_util.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SellerPasswordSecurityController extends GetxController {
  final _authRepository = AuthRepository();

  final RxBool isSaving = false.obs;
  final RxBool currentVisible = false.obs;
  final RxBool newVisible = false.obs;
  final RxBool confirmVisible = false.obs;

  late final TextEditingController currentCtrl;
  late final TextEditingController newCtrl;
  late final TextEditingController confirmCtrl;

  final RxString currentPwd = ''.obs;
  final RxString newPwd = ''.obs;
  final RxString confirmPwd = ''.obs;

  bool get canSave =>
      currentPwd.value.isNotEmpty &&
      newPwd.value.length >= PasswordRules.minLength &&
      newPwd.value.length <= PasswordRules.maxLength &&
      newPwd.value == confirmPwd.value;

  String? get strengthLabel {
    final p = newPwd.value;
    if (p.isEmpty) return null;
    if (p.length < 6) return 'Weak';
    if (p.length < 10) return 'Fair';
    final hasUpper = p.contains(RegExp(r'[A-Z]'));
    final hasNum = p.contains(RegExp(r'[0-9]'));
    final hasSpecial = p.contains(RegExp(r'[!@#\$&*~]'));
    if (hasUpper && hasNum && hasSpecial) return 'Strong';
    return 'Good';
  }

  Color get strengthColor {
    switch (strengthLabel) {
      case 'Weak': return const Color(0xFFDE4560);
      case 'Fair': return const Color(0xFFE39B2D);
      case 'Good': return Luxe.royal;
      case 'Strong': return const Color(0xFF17A07A);
      default: return const Color(0xFFE9E3D3);
    }
  }

  Future<void> save() async {
    if (!canSave || isSaving.value) return;
    isSaving.value = true;

    final token = await AppPreferences.getAccessTokenAsync() ?? '';

    final success = await _authRepository.changePassword(
      token: token,
      currentPassword: currentCtrl.text,
      newPassword: newCtrl.text,
    );

    isSaving.value = false;

    if (!success) {
      ToastUtil.showToast('Incorrect current password. Please try again.');
      return;
    }

    currentCtrl.clear(); newCtrl.clear(); confirmCtrl.clear();
    currentPwd.value = ''; newPwd.value = ''; confirmPwd.value = '';
    Get.back();
    ToastUtil.showToast('Password changed successfully!');
  }

  @override
  void onInit() {
    super.onInit();
    currentCtrl = TextEditingController();
    newCtrl = TextEditingController();
    confirmCtrl = TextEditingController();
  }

  @override
  void onClose() {
    currentCtrl.dispose();
    newCtrl.dispose();
    confirmCtrl.dispose();
    super.onClose();
  }
}
