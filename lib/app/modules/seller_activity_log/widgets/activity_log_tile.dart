import 'package:book_store_app/app/data/models/activity_log/activity_log_model.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

IconData _iconFor(String category) {
  switch (category) {
    case 'products':
      return Icons.inventory_2_outlined;
    case 'orders':
      return Icons.receipt_long_outlined;
    case 'finance':
      return Icons.payments_outlined;
    case 'marketing':
      return Icons.campaign_outlined;
    case 'customers':
      return Icons.people_outline_rounded;
    case 'settings':
      return Icons.settings_outlined;
    case 'security':
      return Icons.shield_outlined;
    case 'loyalty':
      return Icons.card_giftcard_outlined;
    case 'subscriptions':
      return Icons.subscriptions_outlined;
    case 'platform_billing':
      return Icons.account_balance_wallet_outlined;
    case 'platform_plans':
      return Icons.workspace_premium_outlined;
    case 'seo':
      return Icons.search_rounded;
    default:
      return Icons.history_rounded;
  }
}

/// One activity entry. Security alerts use the theme's error colours.
class ActivityLogTile extends StatelessWidget {
  final ActivityLogModel log;
  const ActivityLogTile({super.key, required this.log});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final alert = log.isSecurityAlert;
    final fg = alert ? cs.error : cs.primary;
    final bg = alert ? cs.errorContainer : cs.primaryContainer;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: LuxeSurface(
        padding: const EdgeInsets.all(14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(13)),
            child: Icon(alert ? Icons.warning_amber_rounded : _iconFor(log.category), size: 20, color: fg),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(log.actionLabel, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: cs.onSurface)),
              if (log.description != null && log.description!.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(log.description!, style: TextStyle(fontSize: 12.5, height: 1.35, color: cs.onSurfaceVariant)),
              ],
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                LuxeBadge(log.categoryLabel, tone: alert ? LuxeTone.bad : LuxeTone.muted),
                if (log.actorName != null && log.actorName!.isNotEmpty)
                  Text(log.actorName!, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
              ]),
            ]),
          ),
          const SizedBox(width: 10),
          Text(_relativeTime(log.createdAt), style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
        ]),
      ),
    );
  }

  String _relativeTime(DateTime dt) {
    final local = dt.toLocal();
    final diff = DateTime.now().difference(local);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('MMM d').format(local);
  }
}
