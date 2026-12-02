import 'package:book_store_app/app/components/app_image_picker.dart';
import 'package:book_store_app/app/modules/messaging/controllers/chat_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Composer (Luxe): photo button, rounded text field, gold send button.
class ChatInputBar extends StatelessWidget {
  final ChatController c;
  const ChatInputBar({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Obx(() {
      if (c.isBlocked) {
        return SafeArea(
          top: false,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            child: Center(child: Text("You can't reply to this conversation.".tr, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant))),
          ),
        );
      }

      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 12, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Semantics(
                button: true,
                label: 'Send photo'.tr,
                child: GestureDetector(
                  onTap: c.isSending.value ? null : () => AppImagePicker.show(title: 'Send Photo', onPicked: (file) => c.sendImage(file)),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(color: cs.surface, shape: BoxShape.circle, border: Border.all(color: cs.outlineVariant)),
                    child: const Icon(Icons.image_outlined, size: 22, color: Luxe.goldDeep),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: c.textController,
                  onChanged: c.onInputChanged,
                  onSubmitted: (_) => c.sendText(),
                  textInputAction: TextInputAction.send,
                  cursorColor: Luxe.gold,
                  decoration: InputDecoration(
                    hintText: 'Type a message…'.tr,
                    filled: true,
                    fillColor: cs.surface,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(26), borderSide: BorderSide(color: cs.outlineVariant)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(26), borderSide: BorderSide(color: cs.outlineVariant)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(26), borderSide: const BorderSide(color: Luxe.gold, width: 1.6)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: 'Send message'.tr,
                child: GestureDetector(
                  onTap: c.isSending.value ? null : c.sendText,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(gradient: Luxe.goldGradient, shape: BoxShape.circle, boxShadow: Luxe.shadowGold),
                    alignment: Alignment.center,
                    child: c.isSending.value
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Luxe.onGold))
                        : const Icon(Icons.send_rounded, color: Luxe.onGold),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
