import 'package:book_store_app/app/modules/support_chat/controllers/support_chat_controller.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/app/routes/deep_link_router.dart';
import 'package:book_store_app/config/app_config.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/utils/app_format.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class SupportChatView extends StatefulWidget {
  const SupportChatView({super.key});

  @override
  State<SupportChatView> createState() => _SupportChatViewState();
}

class _SupportChatViewState extends State<SupportChatView> {
  final c = Get.put(SupportChatController());
  final _input = TextEditingController();
  final _scroll = ScrollController();
  Worker? _worker;

  @override
  void initState() {
    super.initState();
    _worker = ever(c.messages, (_) => _toBottom());
  }

  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  void _send() {
    final text = _input.text;
    _input.clear();
    c.send(text);
  }

  Future<void> _onChip(ChatChip chip) async {
    final link = chip.link;
    if (link == null) {
      c.send(chip.label);
      return;
    }
    if (DeepLinkRouter.open(link)) return;
    final uri = link.startsWith('http') ? Uri.parse(link) : Uri.parse(AppConfig.web(link));
    await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
  }

  @override
  void dispose() {
    _worker?.dispose();
    _input.dispose();
    _scroll.dispose();
    Get.delete<SupportChatController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        leadingWidth: 64,
        leading: Center(
          child: Semantics(
            button: true,
            label: 'Back'.tr,
            child: GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(15), border: Border.all(color: cs.outlineVariant)),
                child: const Icon(Icons.arrow_back_rounded, size: 22),
              ),
            ),
          ),
        ),
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(gradient: Luxe.goldGradient, borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.support_agent_rounded, color: Luxe.onGold, size: 22),
            ),
            const SizedBox(width: 10),
            Flexible(child: Text('Edudeen Help'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: Luxe.serif, fontSize: 22, fontWeight: FontWeight.w600, color: cs.onSurface))),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Contact Us'.tr,
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            icon: const Icon(Icons.mail_outline_rounded),
            onPressed: () => Get.toNamed(Routes.contactUsView),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Obx(() => c.notice.value == null
              ? const SizedBox.shrink()
              : Container(
                  margin: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 4),
                  padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 4, 6),
                  decoration: BoxDecoration(color: Luxe.gold.withValues(alpha: .12), borderRadius: BorderRadius.circular(16), border: Border.all(color: Luxe.gold.withValues(alpha: .4))),
                  child: Row(children: [
                    Expanded(child: Text(c.notice.value!, style: TextStyle(fontSize: 13, color: cs.onSurface))),
                    TextButton(style: TextButton.styleFrom(minimumSize: const Size(44, 44), foregroundColor: Luxe.goldDeep), onPressed: () => c.notice.value = null, child: Text('Close'.tr)),
                  ]),
                )),
          Expanded(
            child: Obx(() => ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 12),
                  itemCount: c.messages.length + (c.sending.value ? 1 : 0),
                  itemBuilder: (_, i) {
                    if (i >= c.messages.length) return const _Typing();
                    return _Bubble(entry: c.messages[i]);
                  },
                )),
          ),
          // Quick replies.
          Obx(() => c.chips.isEmpty
              ? const SizedBox.shrink()
              : SizedBox(
                  height: 52,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
                    itemCount: c.chips.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final chip = c.chips[i];
                      return LuxeChip(label: chip.label, selected: false, icon: chip.link == null ? null : Icons.open_in_new_rounded, onTap: () => _onChip(chip));
                    },
                  ),
                )),
          Obx(() => c.pendingContactText.value == null ? const SizedBox.shrink() : _ContactCard(controller: c)),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 6, 12, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: 1000,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      cursorColor: Luxe.gold,
                      decoration: InputDecoration(
                        hintText: 'Type your question…'.tr,
                        counterText: '',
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
                  Obx(() => Semantics(
                        button: true,
                        label: 'Send'.tr,
                        child: GestureDetector(
                          onTap: c.sending.value ? null : _send,
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(gradient: Luxe.goldGradient, shape: BoxShape.circle, boxShadow: Luxe.shadowGold),
                            child: Icon(Icons.send_rounded, color: c.sending.value ? Luxe.onGold.withValues(alpha: .4) : Luxe.onGold),
                          ),
                        ),
                      )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.entry});
  final ChatEntry entry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final mine = entry.author == ChatAuthor.me;
    final fg = mine ? Colors.white : cs.onSurface;
    return LuxeRise(
      child: Align(
        alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              gradient: mine ? Luxe.inkGradient : null,
              color: mine ? null : cs.surface,
              border: mine ? null : Border.all(color: cs.outlineVariant),
              borderRadius: BorderRadiusDirectional.only(
                topStart: const Radius.circular(20),
                topEnd: const Radius.circular(20),
                bottomStart: Radius.circular(mine ? 20 : 6),
                bottomEnd: Radius.circular(mine ? 6 : 20),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (entry.author == ChatAuthor.team)
                  Padding(padding: const EdgeInsets.only(bottom: 3), child: LuxeBadge('Edudeen team'.tr, icon: Icons.verified_rounded)),
                Text(entry.text, style: TextStyle(fontSize: 14, height: 1.4, color: fg)),
                const SizedBox(height: 3),
                Text(AppFormat.date('h:mm a', entry.at), style: TextStyle(fontSize: 12, color: fg.withValues(alpha: 0.6))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Typing extends StatelessWidget {
  const _Typing();

  @override
  Widget build(BuildContext context) {
    return const Align(
      alignment: AlignmentDirectional.centerStart,
      child: Padding(
        padding: EdgeInsets.all(8),
        child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Luxe.gold))),
      ),
    );
  }
}

/// Guests: name + email/phone once, so the Edudeen team can reply
/// (`source: 'needs_contact'` from the chatbot).
class _ContactCard extends StatefulWidget {
  const _ContactCard({required this.controller});
  final SupportChatController controller;

  @override
  State<_ContactCard> createState() => _ContactCardState();
}

class _ContactCardState extends State<_ContactCard> {
  final _name = TextEditingController();
  final _contact = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _contact.dispose();
    super.dispose();
  }

  void _submit() {
    final err = SupportChatController.validateContact(_name.text, _contact.text);
    setState(() => _error = err);
    if (err == null) widget.controller.submitContact(_name.text, _contact.text);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(22), border: Border.all(color: cs.outlineVariant)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('So we can reply, share your name and an email or phone number.'.tr, style: TextStyle(color: cs.onSurface, height: 1.4)),
          const SizedBox(height: 12),
          LuxeField(label: 'Your name'.tr, controller: _name, maxLength: 80, textInputAction: TextInputAction.next),
          const SizedBox(height: 10),
          LuxeField(label: 'Email or phone'.tr, controller: _contact, maxLength: 200, keyboardType: TextInputType.emailAddress, textInputAction: TextInputAction.send, onSubmitted: (_) => _submit(), errorText: _error),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: TextButton(style: TextButton.styleFrom(minimumSize: const Size(0, 48), foregroundColor: Luxe.goldDeep), onPressed: widget.controller.cancelContact, child: Text('Cancel'.tr, style: const TextStyle(fontWeight: FontWeight.w600)))),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: Obx(() => LuxeButton(label: 'Send to Edudeen team'.tr, height: 48, loading: widget.controller.sending.value, onPressed: widget.controller.sending.value ? null : _submit)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
