import 'package:book_store_app/app/modules/seller/widgets/screen_states.dart';
import 'package:flutter/material.dart';

class MessagesEmptyState extends StatelessWidget {
  final bool isArchived;
  const MessagesEmptyState({super.key, this.isArchived = false});

  @override
  Widget build(BuildContext context) => EmptyMessage(
        icon: isArchived ? Icons.archive_outlined : Icons.chat_bubble_outline_rounded,
        title: isArchived ? 'No archived conversations' : 'No messages yet',
        body: isArchived ? 'Conversations you archive will show up here.' : 'Buyer messages will show up here.',
      );
}
