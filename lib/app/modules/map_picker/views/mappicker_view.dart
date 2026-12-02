import 'package:book_store_app/app/components/app_search_field.dart';
import 'package:book_store_app/app/components/custom_app_snack_bar.dart';
import 'package:book_store_app/app/modules/map_picker/controllers/mappicker_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Map picker (Luxe). Pattern: full-screen map, glass back button + search on
/// top, and a bottom address sheet with a gold "Confirm location" CTA.
class MapPickerScreen extends StatelessWidget {
  MapPickerScreen({super.key});

  final controller = Get.put(MapPickerController());

  static const double _pinSize = 46;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final topInset = MediaQuery.of(context).padding.top + 8;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    Widget panel(Widget child) => Container(
          decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(22), border: Border.all(color: cs.outlineVariant.withValues(alpha: .7)), boxShadow: Luxe.shadowSoft(false)),
          child: child,
        );

    return Scaffold(
      body: Stack(
        children: [
          Obx(
            () => GoogleMap(
              initialCameraPosition: CameraPosition(target: controller.currentPosition.value, zoom: 16),
              onMapCreated: controller.onMapCreated,
              onCameraMove: controller.onCameraMove,
              onCameraIdle: controller.onCameraIdle,
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
            ),
          ),

          // Centre pin — shifted up by half its height so the tip (not the
          // centroid) marks the coordinate that gets reverse-geocoded.
          IgnorePointer(
            child: Center(
              child: Transform.translate(
                offset: const Offset(0, -_pinSize / 2),
                child: const Icon(Icons.location_pin, color: Luxe.goldDeep, size: _pinSize),
              ),
            ),
          ),

          // Back button + search
          Positioned(
            top: topInset,
            left: 20,
            right: 20,
            child: Row(
              children: [
                Semantics(
                  button: true,
                  label: 'Back'.tr,
                  child: GestureDetector(
                    onTap: () => Get.back(),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: cs.outlineVariant), boxShadow: Luxe.shadowSoft(false)),
                      child: Icon(Icons.arrow_back_rounded, color: cs.onSurface),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(child: AppSearchField(controller: controller.searchController, staticHint: 'Search location...'.tr, onChanged: controller.searchLocation)),
              ],
            ),
          ),

          // Search results / searching indicator
          Positioned(
            top: topInset + 48 + 12,
            left: 20,
            right: 20,
            child: Obx(() {
              if (controller.isSearching.value) {
                return panel(Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                    const SizedBox(width: 12),
                    Text('Searching...'.tr, style: TextStyle(fontSize: 14, color: cs.onSurface)),
                  ]),
                ));
              }
              if (controller.searchResults.isEmpty) return const SizedBox();
              return panel(
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 280),
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    itemCount: controller.searchResults.length,
                    separatorBuilder: (_, __) => Divider(height: 1, color: cs.outlineVariant),
                    itemBuilder: (context, index) {
                      final location = controller.searchResults[index];
                      return GestureDetector(
                        onTap: () => controller.selectSearchResult(location),
                        behavior: HitTestBehavior.opaque,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 56),
                          child: Padding(
                            padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 14, 10),
                            child: Row(children: [
                              const Icon(Icons.place_outlined, color: Luxe.goldDeep),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(location['name'] ?? '', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: cs.onSurface)),
                                  Text(location['address'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                                ]),
                              ),
                            ]),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            }),
          ),

          // My-location button (hidden while the search panel covers that area)
          PositionedDirectional(
            top: topInset + 48 + 20,
            end: 20,
            child: Obx(() {
              final hidden = controller.isSearching.value || controller.searchResults.isNotEmpty || controller.isPermissionPermanentlyDenied.value;
              if (hidden) return const SizedBox();
              return Semantics(
                button: true,
                label: 'My location'.tr,
                child: GestureDetector(
                  onTap: controller.getCurrentLocation,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(color: cs.surface, shape: BoxShape.circle, border: Border.all(color: cs.outlineVariant), boxShadow: Luxe.shadowSoft(false)),
                    child: const Icon(Icons.my_location_rounded, color: Luxe.goldDeep),
                  ),
                ),
              );
            }),
          ),

          // Permission banner
          Positioned(
            top: topInset + 48 + 20,
            left: 20,
            right: 20,
            child: Obx(() => controller.isPermissionPermanentlyDenied.value
                ? panel(Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(children: [
                      Expanded(child: Text('Location permission is off. Enable it to use your current location.'.tr, style: TextStyle(fontSize: 12, height: 1.4, color: cs.onSurface))),
                      TextButton(style: TextButton.styleFrom(minimumSize: const Size(48, 48), foregroundColor: Luxe.goldDeep), onPressed: controller.openLocationSettings, child: Text('Settings'.tr)),
                    ]),
                  ))
                : const SizedBox()),
          ),

          // Bottom address sheet
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsetsDirectional.fromSTEB(20, 14, 20, bottomInset + 16),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .12), blurRadius: 24, offset: const Offset(0, -6))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: cs.outlineVariant, borderRadius: BorderRadius.circular(2)))),
                  const SizedBox(height: 14),
                  Text('Delivery location'.tr, style: const TextStyle(fontSize: 12, letterSpacing: 1.5, fontWeight: FontWeight.w600, color: Luxe.goldDeep)),
                  const SizedBox(height: 6),
                  Obx(
                    () => controller.isLoading.value
                        ? Row(children: [
                            const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                            const SizedBox(width: 10),
                            Text('Loading address...'.tr, style: TextStyle(fontSize: 14, color: cs.onSurface)),
                          ])
                        : Text(
                            controller.selectedAddress.value.isEmpty ? 'Move the map to select a location'.tr : controller.selectedAddress.value,
                            style: TextStyle(fontFamily: controller.selectedAddress.value.isEmpty ? null : Luxe.serif, fontSize: controller.selectedAddress.value.isEmpty ? 14 : 17, height: 1.3, fontWeight: FontWeight.w600, color: controller.selectedAddress.value.isEmpty ? cs.onSurfaceVariant : cs.onSurface),
                          ),
                  ),
                  const SizedBox(height: 16),
                  Obx(
                    () => LuxeButton(
                      key: const Key('mapConfirm'),
                      label: 'Confirm Location'.tr,
                      icon: Icons.check_rounded,
                      onPressed: controller.isLoading.value
                          ? null
                          : () {
                              if (controller.confirmedAddress != null) {
                                Get.back(result: controller.confirmedAddress);
                              } else {
                                CustomAppSnackbar.error('Please select a location');
                              }
                            },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
