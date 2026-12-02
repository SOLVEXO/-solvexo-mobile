import 'package:book_store_app/app/modules/settings/controllers/settings_controller.dart';
import 'package:book_store_app/app/modules/settings/widgets/settings_tile_widget.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// A labelled group of settings rows on one raised surface.
class SettingsSectionWidget extends StatelessWidget {
  final SettingsSection section;
  const SettingsSectionWidget({super.key, required this.section});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
          child: Text(section.header.tr.toUpperCase(), style: const TextStyle(fontSize: 12, letterSpacing: 1.5, fontWeight: FontWeight.w600, color: Luxe.goldDeep)),
        ),
        LuxeSurface(
          child: Column(
            children: [
              for (var i = 0; i < section.tiles.length; i++) ...[
                SettingsTileWidget(tile: section.tiles[i]),
                if (i < section.tiles.length - 1) Divider(height: 1, indent: 62, color: cs.outlineVariant),
              ],
            ],
          ),
        ),
      ]),
    );
  }
}
