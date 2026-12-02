import 'package:book_store_app/app/data/models/ai_studio/ai_generate_response.dart';
import 'package:book_store_app/app/modules/ai_studio/widgets/insufficient_credits_sheet.dart';
import 'package:get/get.dart';

/// What the server said when a generation could not start for lack of credits.
class AiInsufficient {
  final int? required;
  final int? balance;
  final String? message;
  const AiInsufficient({this.required, this.balance, this.message});
}

/// Shared "run a generate call, handle insufficient credits, surface
/// failures" flow — identical across all 6 AI Studio tools, so each tool
/// controller mixes this in instead of re-implementing it.
///
/// Besides running the call it keeps the state the tool screens draw:
/// [generateError] (error card + Retry), [insufficient] (not enough credits),
/// [aiOff] (Edudeen switched AI off) and [planLockedMessage] (the plan does
/// not include the tool).
mixin AiGenerateHandlingMixin on GetxController {
  String get storeId;
  final RxBool isGenerating = false.obs;
  final RxnString generateError = RxnString();
  final Rxn<AiInsufficient> insufficient = Rxn<AiInsufficient>();
  final RxBool aiOff = false.obs;
  final RxnString planLockedMessage = RxnString();

  Future<T?> runGenerate<T>(Future<AiGenerateOutcome<T>> Function() call) async {
    if (isGenerating.value) return null;
    generateError.value = null;
    insufficient.value = null;
    isGenerating.value = true;
    final outcome = await call();
    isGenerating.value = false;

    if (outcome.isSuccess) {
      aiOff.value = false;
      return outcome.data;
    }

    if (outcome.aiDisabled) {
      aiOff.value = true;
      return null;
    }

    if (outcome.planLocked) {
      planLockedMessage.value = outcome.message ?? '';
      return null;
    }

    if (outcome.insufficientCredits) {
      insufficient.value = AiInsufficient(
        required: outcome.requiredCredits,
        balance: outcome.currentBalance,
        message: outcome.message,
      );
      final bought = await InsufficientCreditsSheet.show(
        storeId: storeId,
        required: outcome.requiredCredits,
        balance: outcome.currentBalance,
        message: outcome.message,
      );
      if (bought) return runGenerate(call);
      return null;
    }

    generateError.value = outcome.message ?? 'Generation failed. Please try again.';
    return null;
  }
}
