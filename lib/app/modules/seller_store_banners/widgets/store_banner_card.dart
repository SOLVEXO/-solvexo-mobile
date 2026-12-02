import 'package:book_store_app/app/components/common_image_view.dart';
import 'package:book_store_app/app/data/models/store_banner/store_banner_model.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';

LuxeTone _statusTone(String status) {
  switch (status) {
    case 'active':
      return LuxeTone.ok;
    case 'scheduled':
      return LuxeTone.blue;
    case 'paused':
      return LuxeTone.warn;
    default:
      return LuxeTone.muted;
  }
}

class StoreBannerCard extends StatelessWidget {
  final StoreBannerModel banner;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onTimeline;

  const StoreBannerCard({super.key, required this.banner, required this.onEdit, required this.onDelete, required this.onPause, required this.onResume, required this.onTimeline});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onEdit,
      behavior: HitTestBehavior.opaque,
      child: LuxeSurface(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(borderRadius: BorderRadius.circular(14), child: CommonImageView(url: banner.imageUrl, height: 64, width: 64, fit: BoxFit.cover)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(child: Text(banner.type[0].toUpperCase() + banner.type.substring(1), style: TextStyle(fontFamily: Luxe.serif, fontSize: 16, fontWeight: FontWeight.w600, color: cs.onSurface))),
                        LuxeBadge(storeBannerStatusLabel(banner.status), tone: _statusTone(banner.status)),
                      ]),
                      if (banner.ctaLabel != null && banner.ctaLabel!.isNotEmpty)
                        Padding(padding: const EdgeInsets.only(top: 2), child: Text('"${banner.ctaLabel}" → ${banner.linkType}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant))),
                      Padding(padding: const EdgeInsets.only(top: 2), child: Text('Order ${banner.order} · Priority ${banner.priority}', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant))),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                _ActionIcon(icon: Icons.history_rounded, label: 'Timeline', onTap: onTimeline),
                if (banner.isActive)
                  _ActionIcon(icon: Icons.pause_circle_outline_rounded, label: 'Pause', onTap: onPause)
                else if (banner.canResume)
                  _ActionIcon(icon: Icons.play_circle_outline_rounded, label: 'Resume', onTap: onResume, color: const Color(0xFF17A07A)),
                _ActionIcon(icon: Icons.delete_outline_rounded, label: 'Delete', onTap: onDelete, color: const Color(0xFFDE4560)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  const _ActionIcon({required this.icon, required this.label, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: SizedBox(width: 48, height: 44, child: Icon(icon, size: 22, color: color ?? Theme.of(context).colorScheme.onSurfaceVariant)),
        ),
      );
}
