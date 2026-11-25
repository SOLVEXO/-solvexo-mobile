import 'package:book_store_app/app/data/models/store/store_announcement_bar_model.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/utils/toast_util.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// A thin colored strip for a seller's storefront announcement
/// (`StorefrontModel.announcementBar`) — sale/coupon/shipping/etc. Shown
/// only while `isCurrentlyVisible` (active + within its scheduling window)
/// and not locally dismissed for this screen session.
class StoreAnnouncementBar extends StatelessWidget {
  final StoreAnnouncementBarModel announcementBar;
  final VoidCallback onDismiss;

  const StoreAnnouncementBar({
    super.key,
    required this.announcementBar,
    required this.onDismiss,
  });

  // Luxe strip: ink for info, gold for sale/coupon, a warm tone for warnings.
  Color get _backgroundColor {
    switch (announcementBar.type) {
      case 'sale':
      case 'coupon':
        return Luxe.goldDeep;
      case 'warning':
        return const Color(0xFFB7791F);
      case 'shipping':
      case 'holiday':
      case 'info':
      default:
        return Luxe.midnight;
    }
  }

  Future<void> _openCtaLink() async {
    final link = announcementBar.ctaLink;
    if (link == null || link.trim().isEmpty) return;
    final uri = Uri.tryParse(link.trim());
    if (uri == null) return;
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched) ToastUtil.showToast('Could not open this link.');
  }

  @override
  Widget build(BuildContext context) {
    if (!announcementBar.isCurrentlyVisible) return const SizedBox.shrink();

    final hasCta = (announcementBar.ctaLabel?.trim().isNotEmpty ?? false) &&
        (announcementBar.ctaLink?.trim().isNotEmpty ?? false);

    return Container(
      width: double.infinity,
      color: _backgroundColor,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              announcementBar.message ?? '',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
            ),
          ),
          if (hasCta) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _openCtaLink,
              behavior: HitTestBehavior.opaque,
              child: Container(
                constraints: const BoxConstraints(minHeight: 32),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .18), borderRadius: BorderRadius.circular(16)),
                child: Text(announcementBar.ctaLabel!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
              ),
            ),
          ],
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onDismiss,
            behavior: HitTestBehavior.opaque,
            child: const SizedBox(width: 44, height: 44, child: Icon(Icons.close_rounded, size: 18, color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
