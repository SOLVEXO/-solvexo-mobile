import 'package:book_store_app/app/components/buyer_states.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Kept for existing callers; it is the shared Luxe error state ([BuyerError]).
class BaseErrorView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;
  const BaseErrorView({
    super.key,
    this.message = 'Something went wrong. Please try again.',
    this.onRetry,
    this.retryLabel = 'Try Again',
  });

  @override
  Widget build(BuildContext context) => BuyerError(message: message.tr, onRetry: onRetry ?? () {});
}
