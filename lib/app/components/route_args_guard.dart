import 'package:book_store_app/app/components/buyer_states.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Is `Get.arguments` a non-null [T] (and, if given, does it pass [test])?
bool hasRouteArgs<T>({bool Function(T value)? test}) {
  final a = Get.arguments;
  return a is T && (test?.call(a) ?? true);
}

/// For screens that cannot work without data handed over by the previous
/// screen (an order, an FAQ, a reset code...). When it is missing - a deep
/// link, a notification link or a restored route - show a calm error with a
/// Back button instead of building the screen (which would throw).
class RouteArgsGuard extends StatelessWidget {
  const RouteArgsGuard({super.key, required this.valid, required this.child});

  /// Whether the arguments the screen needs are there.
  final bool Function() valid;

  /// Builds the real screen; only called when [valid].
  final Widget Function() child;

  @override
  Widget build(BuildContext context) => valid() ? child() : const MissingRouteArgsView();
}

class MissingRouteArgsView extends StatelessWidget {
  const MissingRouteArgsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: BuyerEmpty(
              icon: Icons.link_off_rounded,
              title: "We can't open this page".tr,
              body: 'The information needed for this page is missing. Go back and open it again.'.tr,
              action: LuxeButton(key: const Key('missingArgsBack'), label: 'Back'.tr, icon: Icons.arrow_back_rounded, style: LuxeButtonStyle.ghost, expand: false, height: 46, onPressed: _back),
            ),
          ),
        ]),
      ),
    );
  }

  static void _back() {
    if (Get.key.currentState?.canPop() ?? false) {
      Get.back();
    } else {
      Get.offAllNamed('/home');
    }
  }
}
