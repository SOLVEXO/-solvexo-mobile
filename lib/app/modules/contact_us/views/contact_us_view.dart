import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/data/repositories/premium_repository.dart';
import 'package:book_store_app/app/modules/contact_us/controllers/contact_us_controller.dart';
import 'package:book_store_app/shared_prefrences/app_prefrences.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Contact us (Luxe). Pattern: Account-style hero card + LuxeFields + gold
/// CTA; after sending, a success card replaces the form.
class ContactUsView extends StatefulWidget {
  const ContactUsView({super.key, this.isPremium});

  /// Test hook: skips the server lookup of the membership status.
  final bool? isPremium;

  @override
  State<ContactUsView> createState() => _ContactUsViewState();
}

class _ContactUsViewState extends State<ContactUsView> {
  late final ContactUsController controller = Get.put(ContactUsController());
  bool _premium = false;

  @override
  void initState() {
    super.initState();
    if (widget.isPremium != null) {
      _premium = widget.isPremium!;
    } else {
      _loadPremium();
    }
  }

  // Real data only: the priority note is shown to members and nobody else.
  Future<void> _loadPremium() async {
    try {
      if (!await AppPreferences.isBuyerSession()) return;
      final status = await PremiumRepository().me();
      if (mounted) setState(() => _premium = status.isPremium);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: CustomAppBarTwo(title: 'Contact Us'.tr),
      body: Obx(() {
        if (controller.sent.value) return _Success(onDone: () => Get.back());
        return SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LuxeRise(
                child: LuxeHeroCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(gradient: Luxe.goldGradient, borderRadius: BorderRadius.circular(16)),
                        child: const Icon(Icons.chat_bubble_outline_rounded, color: Luxe.onGold),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("We're here to help".tr, style: const TextStyle(fontFamily: Luxe.serif, fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white)),
                            const SizedBox(height: 4),
                            Text('Send us a message and our support team will get back to you, usually within 24 hours.'.tr, style: const TextStyle(fontSize: 12, height: 1.4, color: Luxe.mutedOnDark)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_premium) ...[
                const SizedBox(height: 12),
                Container(
                  key: const Key('contactPriority'),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Luxe.gold.withValues(alpha: .14), borderRadius: BorderRadius.circular(18), border: Border.all(color: Luxe.gold.withValues(alpha: .5))),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.workspace_premium_rounded, size: 20, color: Luxe.goldDeep),
                      const SizedBox(width: 10),
                      Expanded(child: Text('As a Premium member, your message gets priority support.'.tr, style: TextStyle(fontSize: 14, height: 1.4, color: cs.onSurface))),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Form(
                key: controller.formKey,
                child: Column(
                  children: [
                    LuxeField(label: '${'Your Name'.tr} *', controller: controller.nameController, textInputAction: TextInputAction.next, validator: (v) => controller.validateRequired(v, 'your name')?.tr),
                    const SizedBox(height: 12),
                    LuxeField(label: '${'Email Address'.tr} *', controller: controller.emailController, keyboardType: TextInputType.emailAddress, textInputAction: TextInputAction.next, validator: (v) => controller.validateEmail(v)?.tr),
                    const SizedBox(height: 12),
                    LuxeField(label: '${'Topic'.tr} *', controller: controller.topicController, textInputAction: TextInputAction.next, validator: (v) => controller.validateRequired(v, 'a topic')?.tr),
                    const SizedBox(height: 12),
                    LuxeField(label: '${'Message'.tr} *', controller: controller.messageController, maxLines: 5, keyboardType: TextInputType.multiline, validator: (v) => controller.validateRequired(v, 'a message')?.tr),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Obx(() => LuxeButton(
                    key: const Key('contactSend'),
                    label: controller.isSubmitting.value ? 'Sending...'.tr : 'Send Message'.tr,
                    icon: Icons.send_rounded,
                    onPressed: controller.isSubmitting.value ? null : controller.submit,
                  )),
            ],
          ),
        );
      }),
    );
  }
}

class _Success extends StatelessWidget {
  const _Success({required this.onDone});
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      key: const Key('contactSuccess'),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(gradient: Luxe.goldGradient, borderRadius: BorderRadius.circular(28), boxShadow: Luxe.shadowGold),
              child: const Icon(Icons.check_rounded, size: 42, color: Luxe.onGold),
            ),
            const SizedBox(height: 20),
            Text('Message sent'.tr, style: TextStyle(fontFamily: Luxe.serif, fontSize: 22, fontWeight: FontWeight.w600, color: cs.onSurface)),
            const SizedBox(height: 8),
            Text("Thanks for reaching out — we'll get back to you soon.".tr, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, height: 1.4, color: cs.onSurfaceVariant)),
            const SizedBox(height: 22),
            LuxeButton(label: 'Done'.tr, expand: false, onPressed: onDone),
          ],
        ),
      ),
    );
  }
}
