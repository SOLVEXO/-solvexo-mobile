import 'package:book_store_app/app/components/svg_icon.dart';
import 'package:book_store_app/app/modules/settings/controllers/settings_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';

class SettingsTileWidget extends StatelessWidget {
  final SettingsTile tile;
  const SettingsTileWidget({super.key, required this.tile});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    const danger = Color(0xFFDE4560);
    return LuxeListItem(
      title: tile.title,
      danger: tile.isDanger,
      onTap: tile.onTap,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: tile.isDanger ? danger.withValues(alpha: .12) : Luxe.gold.withValues(alpha: .16),
          borderRadius: BorderRadius.circular(13),
        ),
        alignment: Alignment.center,
        child: SvgIcon(assetName: tile.icon, size: 20, color: tile.isDanger ? danger : Luxe.goldDeep),
      ),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        if (tile.trailing != null) Padding(padding: const EdgeInsetsDirectional.only(end: 6), child: Text(tile.trailing!, style: TextStyle(fontSize: 13, color: tile.isDanger ? danger : cs.onSurfaceVariant))),
        Icon(Icons.chevron_right_rounded, color: tile.isDanger ? danger : cs.onSurfaceVariant),
      ]),
    );
  }
}
