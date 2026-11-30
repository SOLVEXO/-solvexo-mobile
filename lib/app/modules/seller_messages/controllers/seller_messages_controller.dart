import 'dart:async';

import 'package:book_store_app/app/data/models/messaging/conversation_model.dart';
import 'package:book_store_app/app/data/repositories/messaging_repository.dart';
import 'package:book_store_app/app/network/messaging_socket_service.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/shared_prefrences/app_prefrences.dart';
import 'package:book_store_app/utils/toast_util.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum InboxFilter { active, archived }

/// The seller's message inbox for their active store — buyer conversations,
/// scoped by `storeId` (backend requirement for the seller role) with
/// archive/pin/mute inbox management the buyer side doesn't get.
class SellerMessagesController extends GetxController {
  final MessagingRepository _repo = MessagingRepository();

  String storeId = '';
  final RxBool isLoading = true.obs;

  /// The inbox request failed (not "no conversations"): show an error + Retry.
  final RxBool loadFailed = false.obs;
  final RxString searchQuery = ''.obs;
  final TextEditingController searchController = TextEditingController();
  final Rx<InboxFilter> filter = InboxFilter.active.obs;
  final RxBool unreadOnly = false.obs;
  final RxList<ConversationModel> conversations = <ConversationModel>[].obs;

  Timer? _pollTimer;
  static const _pollInterval = Duration(seconds: 15);

  final MessagingSocketService _socket = MessagingSocketService.instance;
  StreamSubscription? _updateSub;

  List<ConversationModel> get filteredConversations {
    var result = conversations.toList();
    if (unreadOnly.value) {
      result = result.where((c) => c.unreadFor('seller') > 0).toList();
    }
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isNotEmpty) {
      result = result.where((c) => c.peerName('seller').toLowerCase().contains(q)).toList();
    }
    return result;
  }

  int get totalUnread => conversations.fold(0, (sum, c) => sum + c.unreadFor('seller'));

  @override
  void onInit() {
    super.onInit();
    _init();
  }

  @override
  void onClose() {
    _pollTimer?.cancel();
    _updateSub?.cancel();
    searchController.dispose();
    super.onClose();
  }

  Future<void> _init() async {
    storeId = await AppPreferences.getStoreId() ?? '';
    await loadConversations();
    // Poll only while the realtime socket is down — `conversation:update`
    // pushes refresh the inbox instantly otherwise.
    _pollTimer = Timer.periodic(_pollInterval, (_) {
      if (!_socket.isConnected.value) loadConversations(silent: true);
    });
    _socket.ensureConnected();
    _updateSub = _socket.onConversationUpdate.listen((_) => loadConversations(silent: true));
  }

  Future<void> loadConversations({bool silent = false}) async {
    if (storeId.isEmpty) {
      isLoading.value = false;
      return;
    }
    if (!silent) isLoading.value = true;
    var failed = false;
    final result = await _repo.getConversations(
      page: 1,
      limit: 50,
      storeId: storeId,
      isArchived: filter.value == InboxFilter.archived,
      onFailure: () => failed = true,
    );
    if (failed) {
      // Keep what is on screen on a silent refresh; otherwise show the error.
      if (!silent || conversations.isEmpty) loadFailed.value = true;
      isLoading.value = false;
      return;
    }
    loadFailed.value = false;
    // Pinned conversations float to the top, preserving the backend's
    // activity-based order within each group (List.sort isn't stable).
    final pinned = result.conversations.where((c) => c.isPinned).toList();
    final rest = result.conversations.where((c) => !c.isPinned).toList();
    conversations.assignAll([...pinned, ...rest]);
    isLoading.value = false;
  }

  void onSearch(String value) => searchQuery.value = value;

  void setFilter(InboxFilter value) {
    if (filter.value == value) return;
    filter.value = value;
    loadConversations();
  }

  /// The three inbox pills — 'all' / 'unread' both read from the active
  /// (non-archived) list, 'unread' just adds a client-side filter on top;
  /// 'archived' switches the backend-scoped list entirely.
  void selectQuickFilter(String key) {
    switch (key) {
      case 'unread':
        unreadOnly.value = true;
        setFilter(InboxFilter.active);
        break;
      case 'archived':
        unreadOnly.value = false;
        setFilter(InboxFilter.archived);
        break;
      default:
        unreadOnly.value = false;
        setFilter(InboxFilter.active);
    }
  }

  void openChat(ConversationModel c) {
    Get.toNamed(Routes.chatView, arguments: {
      'conversationId': c.id,
      'peerName': c.peerName('seller'),
      'peerAvatar': c.peerAvatar('seller'),
    });
  }

  // ── Inbox management ─────────────────────────────────────────────────────

  Future<void> togglePin(ConversationModel c) async {
    final newValue = !c.isPinned;
    await _repo.setPinned(c.id, newValue);
    ToastUtil.showToast(newValue ? 'Pinned to top' : 'Unpinned');
    loadConversations(silent: true);
  }

  Future<void> toggleMute(ConversationModel c) async {
    final newValue = !c.isMuted;
    await _repo.setMuted(c.id, newValue);
    ToastUtil.showToast(newValue ? 'Conversation muted' : 'Conversation unmuted');
    loadConversations(silent: true);
  }

  Future<void> toggleArchive(ConversationModel c) async {
    final newValue = !c.isArchived;
    await _repo.setArchived(c.id, newValue);
    ToastUtil.showToast(newValue ? 'Archived' : 'Restored to inbox');
    loadConversations(silent: true);
  }

  Future<void> deleteConversation(ConversationModel c) async {
    final ok = await _repo.deleteConversation(c.id);
    if (ok) {
      conversations.removeWhere((e) => e.id == c.id);
      ToastUtil.showToast('Conversation removed');
    }
  }
}
